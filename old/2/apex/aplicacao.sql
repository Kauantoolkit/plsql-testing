-- ============================================================================
-- Script: aplicacao.sql
-- Descrição: Criação da aplicação APEX para Sistema de Gestão de Biblioteca
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- Configuração inicial
SET ECHO OFF
SET FEEDBACK OFF
SET SERVEROUTPUT ON

-- Definir variáveis de aplicação
VARIABLE APP_ID NUMBER
VARIABLE WORKSPACE VARCHAR2(100)

EXEC :WORKSPACE := 'INTERNAL';

PROMPT Criando aplicação APEX...

-- Criar aplicação principal (ID automático será atribuído)
-- A aplicação será criada com ID 1000 (ou próximo disponível)

-- Page 1: Dashboard
-- ============================================================================
-- Página 1: Dashboard - Visão geral do sistema
DECLARE
    v_page_id NUMBER := 1;
    v_app_id NUMBER := 1000;
BEGIN
    -- Criar página
    APEX_APPLICATION.CREATE_PAGE(
        p_flow_id => v_app_id,
        p_page_id => v_page_id,
        p_page_name => 'Dashboard',
        p_page_title => 'Sistema de Biblioteca - Dashboard',
        p_template => 'Theme Default: Master Detail',
        p_theme_class => 1,
        p_authentication_id => 'PLUGIN#FLOW_LOGIN',
        p_grid_type => 'FIXED'
    );
    
    -- Região: Cards de Estatísticas
    APEX_APPLICATION.CREATE_REGION(
        p_flow_id => v_app_id,
        p_page_id => v_page_id,
        p_region_name => 'Estatísticas',
        p_template => 'Cards Container',
        p_plug_query => q'[
            SELECT 
                (SELECT COUNT(*) FROM livros WHERE ativo = 1) as total_livros,
                (SELECT COUNT(*) FROM autores WHERE ativo = 1) as total_autores,
                (SELECT COUNT(*) FROM usuarios WHERE ativo = 1) as total_usuarios,
                (SELECT COUNT(*) FROM emprestimos WHERE status = 'ATIVO') as emprestimos_ativos,
                (SELECT COUNT(*) FROM emprestimos WHERE status = 'ATRASHADO') as atrasados
            FROM DUAL
        ]'
    );
    
    -- Card: Total de Livros
    APEX_APPLICATION.CREATE_PAGE_ITEM(
        p_flow_id => v_app_id,
        p_page_id => v_page_id,
        p_item_name => 'P1_TOTAL_LIVROS',
        p_item_label => 'Total de Livros',
        p_item_type => 'DISPLAY_ONLY',
        p_region_id => null
    );
    
    COMMIT;
END;
/

PROMPT Aplicação básica criada com sucesso!
PROMPT Para completar, use o APEX Application Builder para customizar as páginas.

-- Nota: Este é um template básico. A aplicação completa deve ser criada
-- manualmente no APEX Application Builder ou usando export/import de uma aplicação.

