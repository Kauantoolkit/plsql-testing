-- ============================================================================
-- Script: pacote_autorizacao.sql
-- Descrição: Package RBAC (Role Based Access Control)
-- Autor: BLACKBOXAI
-- ============================================================================

CREATE OR REPLACE PACKAGE pkg_autorizacao AS

    -- Constantes permissões
    PERMISSAO_LIVROS_CRUD CONSTANT VARCHAR2(10) := 'LIVROS_CRUD';
    PERMISSAO_USUARIOS_CRUD CONSTANT VARCHAR2(12) := 'USUARIOS_CRUD';
PERMISSAO_EMPRESTIMOS_CRUD CONSTANT VARCHAR2(16) := 'EMPRESTIMOS_CRUD';
    PERMISSAO_RESERVAS CONSTANT VARCHAR2(10) := 'RESERVAS';
    PERMISSAO_RELATORIOS CONSTANT VARCHAR2(12) := 'RELATORIOS';
    
    -- Função principal: tem permissão?
    FUNCTION tem_permissao(
        p_id_usuario NUMBER,
        p_acao VARCHAR2  -- 'LIVROS_CRUD', 'USUARIOS_READ', etc
    ) RETURN BOOLEAN;
    
    -- Verificar perfil específico
    FUNCTION eh_admin(p_id_usuario NUMBER) RETURN BOOLEAN;
    FUNCTION eh_bibliotecario(p_id_usuario NUMBER) RETURN BOOLEAN;
    FUNCTION eh_usuario(p_id_usuario NUMBER) RETURN BOOLEAN;
    
    -- Obter permissões JSON do usuário
    FUNCTION get_permissoes_usuario(p_id_usuario NUMBER) RETURN CLOB;
    
    -- Log de tentativas não autorizadas (auditoria)
    PROCEDURE log_acesso_negado(
        p_id_usuario NUMBER,
        p_acao VARCHAR2,
        p_ip VARCHAR2
    );

END pkg_autorizacao;
/

CREATE OR REPLACE PACKAGE BODY pkg_autorizacao AS

    -- ============================================
    -- FUNÇÃO PRINCIPAL: Verifica permissão específica
    -- ============================================
    FUNCTION tem_permissao(
        p_id_usuario NUMBER,
        p_acao VARCHAR2
    ) RETURN BOOLEAN IS
        v_permissoes CLOB;
        v_id_perfil NUMBER;
    BEGIN
        
        -- Usuário 1 é superadmin sempre
        IF p_id_usuario = 1 THEN RETURN TRUE; END IF;
        
        -- Obter permissões JSON
        SELECT p.permissoes INTO v_permissoes
        FROM usuarios u
        JOIN perfis p ON u.id_perfil = p.id_perfil
        WHERE u.id_usuario = p_id_usuario;
        
        -- Verificar se ação existe no JSON (simplificado)
        RETURN (INSTR(UPPER(v_permissoes), UPPER(p_acao)) > 0 OR 
                INSTR(UPPER(v_permissoes), '"ALL"') > 0);
                
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN RETURN FALSE;
    END tem_permissao;
    
    -- Perfis específicos
    FUNCTION eh_admin(p_id_usuario NUMBER) RETURN BOOLEAN IS
    BEGIN
        RETURN pkg_autenticacao.validar_token(NULL) = 1 OR 
               tem_permissao(p_id_usuario, 'USUARIOS_CRUD');
    END eh_admin;
    
    FUNCTION eh_bibliotecario(p_id_usuario NUMBER) RETURN BOOLEAN IS
        v_perfil VARCHAR2(50);
    BEGIN
        SELECT p.nome INTO v_perfil
        FROM usuarios u JOIN perfis p ON u.id_perfil = p.id_perfil
        WHERE u.id_usuario = p_id_usuario;
        RETURN v_perfil = 'BIBLIOTECARIO';
    EXCEPTION WHEN NO_DATA_FOUND THEN RETURN FALSE;
    END eh_bibliotecario;
    
    FUNCTION eh_usuario(p_id_usuario NUMBER) RETURN BOOLEAN IS
    BEGIN
        RETURN tem_permissao(p_id_usuario, 'EMPRESTIMOS_CRUD');
    END eh_usuario;
    
    -- ============================================
    -- Obter permissões como JSON
    -- ============================================
    FUNCTION get_permissoes_usuario(p_id_usuario NUMBER) RETURN CLOB IS
        v_permissoes CLOB;
    BEGIN
        SELECT p.permissoes INTO v_permissoes
        FROM usuarios u JOIN perfis p ON u.id_perfil = p.id_perfil
        WHERE u.id_usuario = p_id_usuario;
        RETURN v_permissoes;
    EXCEPTION WHEN NO_DATA_FOUND THEN RETURN '{}';
    END get_permissoes_usuario;
    
    -- ============================================
    -- Log auditoria acesso negado
    -- ============================================
    PROCEDURE log_acesso_negado(
        p_id_usuario NUMBER,
        p_acao VARCHAR2,
        p_ip VARCHAR2
    ) IS
    BEGIN
        INSERT INTO log_auditoria (tabela_afetada, operacao, usuario, dadosnovos)
        VALUES ('AUTORIZACAO', 'NEGADO', 'USER', 
                '{"acao":"' || p_acao || '", "ip":"' || p_ip || '"}');
        COMMIT;
    END log_acesso_negado;

END pkg_autorizacao;
/

