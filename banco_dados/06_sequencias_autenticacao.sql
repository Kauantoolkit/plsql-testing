-- ============================================================================
-- Script: 06_sequencias_autenticacao.sql  
-- Descrição: Sequences para novas tabelas de autenticação
-- ============================================================================

-- Sequence PERFIS
CREATE SEQUENCE seq_perfis
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- Sequence RESERVAS  
CREATE SEQUENCE seq_reservas
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- Sequence NOTIFICACOES
CREATE SEQUENCE seq_notificacoes
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

PRINT '✅ Sequences de autenticação criadas!'
/

