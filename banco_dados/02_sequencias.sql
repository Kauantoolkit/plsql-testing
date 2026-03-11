-- ============================================================================
-- Script: 02_sequencias.sql
-- Descrição: Criação das sequências (sequences) para geração de IDs automáticos
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- Sequence para Autores
CREATE SEQUENCE seq_autores
    START WITH 1
    INCREMENT BY 1
    NOMAXVALUE
    NOCYCLE
    CACHE 20;

-- Sequence para Usuarios
CREATE SEQUENCE seq_usuarios
    START WITH 1
    INCREMENT BY 1
    NOMAXVALUE
    NOCYCLE
    CACHE 20;

-- Sequence para Livros
CREATE SEQUENCE seq_livros
    START WITH 1
    INCREMENT BY 1
    NOMAXVALUE
    NOCYCLE
    CACHE 20;

-- Sequence para Emprestimos
CREATE SEQUENCE seq_emprestimos
    START WITH 1
    INCREMENT BY 1
    NOMAXVALUE
    NOCYCLE
    CACHE 20;

-- Sequence para Log de Auditoria
CREATE SEQUENCE seq_log_auditoria
    START WITH 1
    INCREMENT BY 1
    NOMAXVALUE
    NOCYCLE
    CACHE 20;

/

