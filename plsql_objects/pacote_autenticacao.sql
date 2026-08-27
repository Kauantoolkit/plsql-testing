-- ============================================================================
-- Script: pacote_autenticacao.sql
-- Fixes:
--  - ORA-28827 (uso correto de DBMS_CRYPTO.HASH_SH256)
--  - melhoria na validação de token
-- Padronizado como VERSÃO OFICIAL (era _fixed.sql)
-- ============================================================================

CREATE OR REPLACE PACKAGE pkg_autenticacao AS

    -- Constantes de segurança
    MAX_TENTATIVAS NUMBER := 5;
    BLOQUEIO_MINUTOS NUMBER := 30;
    TOKEN_EXPIRACAO NUMBER := 3600;       -- 1 hora
    REFRESH_EXPIRACAO NUMBER := 604800;   -- 7 dias

    PROCEDURE registrar_login(
        p_email usuarios.email%TYPE,
        p_senha VARCHAR2,
        p_ip VARCHAR2,
        p_user_agent VARCHAR2,
        p_token OUT VARCHAR2,
        p_refresh_token OUT VARCHAR2,
        p_id_usuario OUT NUMBER
    );

    FUNCTION validar_token(p_token VARCHAR2) RETURN NUMBER;

    PROCEDURE registrar_sessao(
        p_id_usuario NUMBER,
        p_token VARCHAR2,
        p_refresh_token VARCHAR2,
        p_ip VARCHAR2,
        p_user_agent VARCHAR2
    );

    PROCEDURE invalidar_sessao(p_token_hash VARCHAR2);

    PROCEDURE logout_usuario(p_id_usuario NUMBER);

    FUNCTION hash_senha(p_senha VARCHAR2, p_salt VARCHAR2) RETURN VARCHAR2;

    FUNCTION gerar_jwt(p_id_usuario NUMBER, p_perfil VARCHAR2) RETURN VARCHAR2;

    FUNCTION validar_senha(p_id_usuario NUMBER, p_senha VARCHAR2) RETURN BOOLEAN;

    PROCEDURE reset_senha(p_id_usuario NUMBER, p_nova_senha VARCHAR2);

    FUNCTION usuario_bloqueado(p_id_usuario NUMBER) RETURN BOOLEAN;

END pkg_autenticacao;
/
--------------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE BODY pkg_autenticacao AS
--------------------------------------------------------------------------------

PROCEDURE registrar_login(
    p_email usuarios.email%TYPE,
    p_senha VARCHAR2,
    p_ip VARCHAR2,
    p_user_agent VARCHAR2,
    p_token OUT VARCHAR2,
    p_refresh_token OUT VARCHAR2,
    p_id_usuario OUT NUMBER
) IS
    v_senha_hash senhas_usuarios.senha_hash%TYPE;
    v_salt senhas_usuarios.salt%TYPE;
    v_tentativas NUMBER;
    v_bloqueado_ate senhas_usuarios.bloqueado_ate%TYPE;
    v_perfil perfis.nome%TYPE;
BEGIN

    SELECT u.id_usuario, su.senha_hash, su.salt,
           su.tentativas_falhas, su.bloqueado_ate, p.nome
    INTO p_id_usuario, v_senha_hash, v_salt,
         v_tentativas, v_bloqueado_ate, v_perfil
    FROM usuarios u
    JOIN senhas_usuarios su ON u.id_usuario = su.id_usuario
    JOIN perfis p ON u.id_perfil = p.id_perfil
    WHERE LOWER(u.email) = LOWER(p_email)
      AND u.ativo = 1;

    IF v_bloqueado_ate IS NOT NULL AND v_bloqueado_ate > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20001,'Conta bloqueada.');
    END IF;

    IF NOT validar_senha(p_id_usuario, p_senha) THEN
        UPDATE senhas_usuarios
        SET tentativas_falhas = tentativas_falhas + 1,
            bloqueado_ate = CASE
                WHEN tentativas_falhas + 1 >= MAX_TENTATIVAS
                THEN SYSDATE + (BLOQUEIO_MINUTOS/1440)
                ELSE NULL
            END
        WHERE id_usuario = p_id_usuario;

        COMMIT;
        RAISE_APPLICATION_ERROR(-20002,'Senha inválida.');
    END IF;

    UPDATE senhas_usuarios
    SET tentativas_falhas = 0,
        data_ultimo_acesso = SYSDATE,
        ultimo_ip = p_ip
    WHERE id_usuario = p_id_usuario;

    UPDATE usuarios
    SET data_ultimo_login = SYSDATE
    WHERE id_usuario = p_id_usuario;

    p_token := gerar_jwt(p_id_usuario, v_perfil);
    p_refresh_token := DBMS_RANDOM.STRING('X',64);

    registrar_sessao(p_id_usuario,p_token,p_refresh_token,p_ip,p_user_agent);

    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003,'Email ou senha inválidos');
END registrar_login;

--------------------------------------------------------------------------------

FUNCTION validar_token(p_token VARCHAR2) RETURN NUMBER IS
    v_id_usuario NUMBER;
    v_token_hash VARCHAR2(512);
BEGIN

    v_token_hash :=
        LOWER(RAWTOHEX(
            DBMS_CRYPTO.HASH(
                UTL_RAW.CAST_TO_RAW(p_token),
                DBMS_CRYPTO.HASH_SH256
            )
        ));

    SELECT id_usuario
    INTO v_id_usuario
    FROM sessoes
    WHERE token_hash = v_token_hash
      AND ativo = 1
      AND expiracao > SYSDATE;

    RETURN v_id_usuario;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END validar_token;

--------------------------------------------------------------------------------

PROCEDURE registrar_sessao(
    p_id_usuario NUMBER,
    p_token VARCHAR2,
    p_refresh_token VARCHAR2,
    p_ip VARCHAR2,
    p_user_agent VARCHAR2
) IS
    v_token_hash VARCHAR2(512);
BEGIN

    v_token_hash :=
        LOWER(RAWTOHEX(
            DBMS_CRYPTO.HASH(
                UTL_RAW.CAST_TO_RAW(p_token),
                DBMS_CRYPTO.HASH_SH256
            )
        ));

    INSERT INTO sessoes(
        id_sessao,id_usuario,token_hash,refresh_token,
        expiracao,ip_origem,user_agent
    )
    VALUES(
        SYS_GUID(),p_id_usuario,v_token_hash,p_refresh_token,
        SYSDATE + (TOKEN_EXPIRACAO/86400),
        p_ip,p_user_agent
    );

END registrar_sessao;

--------------------------------------------------------------------------------

PROCEDURE invalidar_sessao(p_token_hash VARCHAR2) IS
BEGIN
    UPDATE sessoes
    SET ativo = 0,
        expiracao = SYSDATE
    WHERE token_hash = p_token_hash;
END invalidar_sessao;

--------------------------------------------------------------------------------

PROCEDURE logout_usuario(p_id_usuario NUMBER) IS
BEGIN
    UPDATE sessoes
    SET ativo = 0
    WHERE id_usuario = p_id_usuario;
END logout_usuario;

--------------------------------------------------------------------------------

FUNCTION hash_senha(p_senha VARCHAR2,p_salt VARCHAR2)
RETURN VARCHAR2 IS
BEGIN

    RETURN LOWER(
        RAWTOHEX(
            DBMS_CRYPTO.HASH(
                UTL_RAW.CAST_TO_RAW(p_senha||p_salt),
                DBMS_CRYPTO.HASH_SH256
            )
        )
    );

END hash_senha;

--------------------------------------------------------------------------------

FUNCTION gerar_jwt(p_id_usuario NUMBER,p_perfil VARCHAR2)
RETURN VARCHAR2 IS

    v_header VARCHAR2(200) := '{"alg":"HS256","typ":"JWT"}';

    v_payload VARCHAR2(500) :=
          '{'
       || '"id_usuario":'||p_id_usuario||','
       || '"perfil":"' ||p_perfil||'",'
       || '"iat":'||ROUND((SYSDATE-DATE '1970-01-01')*86400)||','
       || '"exp":'||ROUND(((SYSDATE-DATE '1970-01-01')*86400+TOKEN_EXPIRACAO))
       || '}';

    v_signature VARCHAR2(512);

BEGIN

    v_signature :=
        LOWER(RAWTOHEX(
            DBMS_CRYPTO.HASH(
                UTL_RAW.CAST_TO_RAW(v_header||'.'||v_payload),
                DBMS_CRYPTO.HASH_SH256
            )
        ));

    RETURN v_header||'.'||v_payload||'.'||v_signature;

END gerar_jwt;

--------------------------------------------------------------------------------

FUNCTION validar_senha(
    p_id_usuario NUMBER,
    p_senha VARCHAR2
) RETURN BOOLEAN IS

    v_hash_stored senhas_usuarios.senha_hash%TYPE;
    v_salt senhas_usuarios.salt%TYPE;

BEGIN

    SELECT senha_hash,salt
    INTO v_hash_stored,v_salt
    FROM senhas_usuarios
    WHERE id_usuario = p_id_usuario;

    RETURN hash_senha(p_senha,v_salt) = v_hash_stored;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN FALSE;
END validar_senha;

--------------------------------------------------------------------------------

PROCEDURE reset_senha(
    p_id_usuario NUMBER,
    p_nova_senha VARCHAR2
) IS

    v_salt VARCHAR2(32) :=
        DBMS_RANDOM.STRING('A',20) ||
        TO_CHAR(SYSTIMESTAMP,'YYYYMMDDHH24MISS');

BEGIN

    UPDATE senhas_usuarios
    SET senha_hash = hash_senha(p_nova_senha,v_salt),
        salt = v_salt,
        tentativas_falhas = 0,
        bloqueado_ate = NULL
    WHERE id_usuario = p_id_usuario;

END reset_senha;

--------------------------------------------------------------------------------

FUNCTION usuario_bloqueado(
    p_id_usuario NUMBER
) RETURN BOOLEAN IS

    v_bloqueado_ate senhas_usuarios.bloqueado_ate%TYPE;

BEGIN

    SELECT bloqueado_ate
    INTO v_bloqueado_ate
    FROM senhas_usuarios
    WHERE id_usuario = p_id_usuario;

    RETURN v_bloqueado_ate IS NOT NULL
       AND v_bloqueado_ate > SYSDATE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN FALSE;
END usuario_bloqueado;

--------------------------------------------------------------------------------
END pkg_autenticacao;

