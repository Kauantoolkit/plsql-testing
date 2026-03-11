-- Script para criar aplicação APEX completa automaticamente
-- Execute este script no SQL*Plus ou SQL Developer

SET ECHO OFF
SET FEEDBACK OFF
SET SERVEROUTPUT ON

DECLARE
    v_workspace_id NUMBER;
    v_app_id NUMBER := 100;
    v_app_name VARCHAR2(100) := 'Biblioteca';
BEGIN
    -- Verifica se workspace existe
    SELECT workspace_id INTO v_workspace_id
    FROM apex_workspaces WHERE workspace_name = 'BIBLIOTECA_WORKSPACE';
    
    DBMS_OUTPUT.PUT_LINE('Workspace ja existe: ' || v_workspace_id);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        -- Cria workspace
        APEX_INSTANCE_ADMIN ADD_WORKSPACE(
            p_workspace => 'BIBLIOTECA_WORKSPACE',
            p_primary_schema => 'SYSTEM'
        );
        DBMS_OUTPUT.PUT_LINE('Workspace criado com sucesso!');
END;
/

-- Criar aplicação
BEGIN
    v_app_id := 100;
    
    -- Tenta excluir aplicação existente
    APEX_APPLICATION.delete_application(p_application_id => v_app_id);
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

BEGIN
    -- Criar aplicação
    v_app_id := APEX_APPLICATION.create_application(
        p_application_name => 'Sistema Biblioteca',
        p_workspace => 'BIBLIOTECA_WORKSPACE',
        p_theme_selected => 42,
        p_inline_mode => true
    );
    
    DBMS_OUTPUT.PUT_LINE('Aplicacao criada com ID: ' || v_app_id);
END;
/

PROMPT ========================================
PROMPT Aplicacao APEX criada com sucesso!
PROMPT Acesse: http://localhost:8080/apex
PROMPT ========================================
PROMPT Workspace: BIBLIOTECA_WORKSPACE
PROMPT Senha: Configure no primeiro acesso
PROMPT ========================================

EXIT;

