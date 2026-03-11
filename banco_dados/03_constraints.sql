-- ============================================================================
-- Script: 03_constraints.sql
-- Descrição: Adição de constraints e chaves estrangeiras
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- ============================================================================
-- Observação: As chaves primárias já foram criadas nas tabelas.
-- Este script adiciona as chaves estrangeiras e outras constraints
-- ============================================================================

-- Constraints para tabela AUTORES
ALTER TABLE autores 
ADD CONSTRAINT chk_ativo_autor CHECK (ativo IN (0, 1));

-- Constraints para tabela USUARIOS
ALTER TABLE usuarios 
ADD CONSTRAINT chk_ativo_usuario CHECK (ativo IN (0, 1));

ALTER TABLE usuarios 
ADD CONSTRAINT chk_tipo_usuario CHECK (tipo_usuario IN ('ALUNO', 'PROFESSOR', 'FUNCIONARIO'));

-- Constraints para tabela LIVROS
ALTER TABLE livros 
ADD CONSTRAINT chk_ativo_livro CHECK (ativo IN (0, 1));

ALTER TABLE livros 
ADD CONSTRAINT chk_quantidade_positiva CHECK (quantidade_total > 0);

-- Constraints para tabela EMPRESTIMOS
ALTER TABLE emprestimos 
ADD CONSTRAINT chk_status_emprestimo CHECK (status IN ('ATIVO', 'DEVOLVIDO', 'ATRASADO'));

ALTER TABLE emprestimos 
ADD CONSTRAINT chk_datas_emprestimo CHECK (data_devolucao_prevista >= data_emprestimo);

-- Criar sinônimos públicos (opcional)
-- GRANT SELECT ON autores TO PUBLIC;
-- GRANT SELECT ON usuarios TO PUBLIC;
-- GRANT SELECT ON livros TO PUBLIC;
-- GRANT SELECT ON emprestimos TO PUBLIC;

/

