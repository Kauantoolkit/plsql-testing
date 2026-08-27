-- ============================================================================
-- Script: pacote_usuarios.sql  
-- Descrição: CRUD USUARIOS evoluído + perfil + notificações
-- Autor: BLACKBOXAI
-- ============================================================================

CREATE OR REPLACE PACKAGE pkg_usuarios AS

    PROCEDURE inserir_usuario(
        p_nome VARCHAR2,
        p_cpf VARCHAR2,
        p_email VARCHAR2,
        p_telefone VARCHAR2,
        p_endereco VARCHAR2,
        p_tipo_usuario VARCHAR2 DEFAULT 'USUARIO',
        p_senha VARCHAR2  -- senha PLAIN (será hash)
    );
    
    PROCEDURE atualizar_usuario(
        p_id_usuario NUMBER,
        p_nome VARCHAR2,
        p_email VARCHAR2,
        p_telefone VARCHAR2,
        p_endereco VARCHAR2,
        p_ativo NUMBER
    );
    
    PROCEDURE alterar_senha(
        p_id_usuario NUMBER,
        p_senha_atual VARCHAR2,
        p_nova_senha VARCHAR2
    );
    
    FUNCTION buscar_usuario(p_email VARCHAR2) RETURN SYS_REFCURSOR;
    
    PROCEDURE listar_usuarios(p_cursor OUT SYS_REFCURSOR);
    
    PROCEDURE listar_usuarios_perfil(
        p_id_perfil NUMBER,
        p_cursor OUT SYS_REFCURSOR
    );
    
    FUNCTION count_usuarios_ativos RETURN NUMBER;
    
    -- Notificacao utils
    PROCEDURE enviar_notificacao(
        p_id_usuario NUMBER,
        p_titulo VARCHAR2,
        p_mensagem CLOB,
        p_tipo VARCHAR2 DEFAULT 'INFO'
    );

END pkg_usuarios;
/

CREATE OR REPLACE PACKAGE BODY pkg_usuarios AS

    PROCEDURE inserir_usuario(
        p_nome VARCHAR2,
        p_cpf VARCHAR2,
        p_email VARCHAR2,
        p_telefone VARCHAR2,
        p_endereco VARCHAR2,
        p_tipo_usuario VARCHAR2 DEFAULT 'USUARIO',
        p_senha VARCHAR2
    ) IS
        v_id_usuario NUMBER;
        v_salt VARCHAR2(32);
        v_id_perfil NUMBER;
    BEGIN
        
        -- Obter perfil baseado no tipo
        SELECT id_perfil INTO v_id_perfil
        FROM perfis 
        WHERE nome = CASE p_tipo_usuario
            WHEN 'ALUNO' THEN 'USUARIO'
            WHEN 'PROFESSOR' THEN 'USUARIO' 
            WHEN 'FUNCIONARIO' THEN 'BIBLIOTECARIO'
            ELSE p_tipo_usuario
        END;
        
        -- Inserir usuario
        INSERT INTO usuarios (
            id_usuario, nome, cpf, email, telefone, endereco, 
            tipo_usuario, id_perfil, ativo
        ) VALUES (
            seq_usuarios.NEXTVAL, p_nome, p_cpf, p_email, p_telefone, 
            p_endereco, p_tipo_usuario, v_id_perfil, 1
        ) RETURNING id_usuario INTO v_id_usuario;
        
        -- Gerar salt + hash senha
        v_salt := DBMS_RANDOM.STRING('A', 20) || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISS');
        
        INSERT INTO senhas_usuarios (id_usuario, senha_hash, salt)
        VALUES (v_id_usuario, pkg_autenticacao.hash_senha(p_senha, v_salt), v_salt);
        
        -- Notificacao de boas-vindas
        enviar_notificacao(v_id_usuario, 'Bem-vindo!', 
            'Sua conta foi criada com sucesso. Senha inicial: ' || p_senha);
            
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Usuario #' || v_id_usuario || ' criado!');
        
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
    END inserir_usuario;
    
    PROCEDURE atualizar_usuario(
        p_id_usuario NUMBER,
        p_nome VARCHAR2,
        p_email VARCHAR2,
        p_telefone VARCHAR2,
        p_endereco VARCHAR2,
        p_ativo NUMBER
    ) IS
    BEGIN
        UPDATE usuarios SET
            nome = p_nome,
            email = p_email,
            telefone = p_telefone,
            endereco = p_endereco,
            ativo = p_ativo
        WHERE id_usuario = p_id_usuario;
        
        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Usuario não encontrado');
        END IF;
        
        COMMIT;
    END atualizar_usuario;
    
    PROCEDURE alterar_senha(
        p_id_usuario NUMBER,
        p_senha_atual VARCHAR2,
        p_nova_senha VARCHAR2
    ) IS
    BEGIN
        IF NOT pkg_autenticacao.validar_senha(p_id_usuario, p_senha_atual) THEN
            RAISE_APPLICATION_ERROR(-20002, 'Senha atual inválida');
        END IF;
        
        pkg_autenticacao.reset_senha(p_id_usuario, p_nova_senha);
        COMMIT;
    END alterar_senha;
    
    FUNCTION buscar_usuario(p_email VARCHAR2) RETURN SYS_REFCURSOR IS
        p_cursor SYS_REFCURSOR;
    BEGIN
        OPEN p_cursor FOR
            SELECT u.*, p.nome as perfil_nome
            FROM usuarios u
            LEFT JOIN perfis p ON u.id_perfil = p.id_perfil
            WHERE LOWER(u.email) = LOWER(p_email);
        RETURN p_cursor;
    END buscar_usuario;
    
    PROCEDURE listar_usuarios(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT u.*, p.nome as perfil_nome, 
                   su.tentativas_falhas,
                   CASE WHEN su.bloqueado_ate > SYSDATE THEN 'SIM' ELSE 'NAO' END as bloqueado
            FROM usuarios u
            LEFT JOIN perfis p ON u.id_perfil = p.id_perfil
            LEFT JOIN senhas_usuarios su ON u.id_usuario = su.id_usuario
            ORDER BY u.nome;
    END listar_usuarios;
    
    PROCEDURE listar_usuarios_perfil(
        p_id_perfil NUMBER,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT u.* FROM usuarios u 
            WHERE u.id_perfil = p_id_perfil 
            ORDER BY u.nome;
    END listar_usuarios_perfil;
    
    FUNCTION count_usuarios_ativos RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_total FROM usuarios WHERE ativo = 1;
        RETURN v_total;
    END count_usuarios_ativos;
    
    PROCEDURE enviar_notificacao(
        p_id_usuario NUMBER,
        p_titulo VARCHAR2,
        p_mensagem CLOB,
        p_tipo VARCHAR2 DEFAULT 'INFO'
    ) IS
    BEGIN
        INSERT INTO notificacoes (id_notificacao, id_usuario, titulo, mensagem, tipo_notificacao)
        VALUES (seq_notificacoes.NEXTVAL, p_id_usuario, p_titulo, p_mensagem, p_tipo);
        COMMIT;
    END enviar_notificacao;

END pkg_usuarios;
/

