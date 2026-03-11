-- ============================================================================
-- Script: triggers_auditoria.sql
-- Descrição: Triggers para auditoria do sistema de biblioteca
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- ============================================================================
-- TRIGGER 1: Auditoria de Inserção na tabela AUTORES
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_auditoria_autores_insert
AFTER INSERT ON autores
FOR EACH ROW
DECLARE
    v_dados_novos CLOB;
BEGIN
    -- Monta JSON com os dados novos
    v_dados_novos := '{"id_autor": ' || :NEW.id_autor || 
                     ', "nome": "' || :NEW.nome || 
                     '", "nacionalidade": "' || NVL(:NEW.nacionalidade, 'null') || 
                     '", "data_nascimento": "' || NVL(TO_CHAR(:NEW.data_nascimento, 'YYYY-MM-DD'), 'null') || 
                     '", "ativo": ' || :NEW.ativo || '}';
    
    INSERT INTO log_auditoria (
        id_log, tabela_afetada, operacao, usuario, dadosnovos
    ) VALUES (
        seq_log_auditoria.NEXTVAL, 
        'AUTORES', 
        'INSERT', 
        USER, 
        v_dados_novos
    );
END;
/

-- ============================================================================
-- TRIGGER 2: Auditoria de Atualização na tabela AUTORES
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_auditoria_autores_update
AFTER UPDATE ON autores
FOR EACH ROW
DECLARE
    v_dados_antigos CLOB;
    v_dados_novos CLOB;
BEGIN
    -- Monta JSON com os dados antigos
    v_dados_antigos := '{"id_autor": ' || :OLD.id_autor || 
                       ', "nome": "' || :OLD.nome || 
                       '", "nacionalidade": "' || NVL(:OLD.nacionalidade, 'null') || 
                       '", "ativo": ' || :OLD.ativo || '}';
    
    -- Monta JSON com os dados novos
    v_dados_novos := '{"id_autor": ' || :NEW.id_autor || 
                     ', "nome": "' || :NEW.nome || 
                     '", "nacionalidade": "' || NVL(:NEW.nacionalidade, 'null') || 
                     '", "ativo": ' || :NEW.ativo || '}';
    
    INSERT INTO log_auditoria (
        id_log, tabela_afetada, operacao, usuario, dados_antigos, dadosnovos
    ) VALUES (
        seq_log_auditoria.NEXTVAL, 
        'AUTORES', 
        'UPDATE', 
        USER, 
        v_dados_antigos,
        v_dados_novos
    );
END;
/

-- ============================================================================
-- TRIGGER 3: Auditoria de Exclusão na tabela AUTORES
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_auditoria_autores_delete
AFTER DELETE ON autores
FOR EACH ROW
DECLARE
    v_dados_antigos CLOB;
BEGIN
    -- Monta JSON com os dados antigos
    v_dados_antigos := '{"id_autor": ' || :OLD.id_autor || 
                       ', "nome": "' || :OLD.nome || 
                       '", "nacionalidade": "' || NVL(:OLD.nacionalidade, 'null') || 
                       '", "ativo": ' || :OLD.ativo || '}';
    
    INSERT INTO log_auditoria (
        id_log, tabela_afetada, operacao, usuario, dados_antigos
    ) VALUES (
        seq_log_auditoria.NEXTVAL, 
        'AUTORES', 
        'DELETE', 
        USER, 
        v_dados_antigos
    );
END;
/

-- ============================================================================
-- TRIGGER 4: Auditoria de Livros (INSERT, UPDATE, DELETE)
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_auditoria_livros
AFTER INSERT OR UPDATE OR DELETE ON livros
FOR EACH ROW
DECLARE
    v_operacao VARCHAR2(10);
    v_dados_antigos CLOB;
    v_dados_novos CLOB;
BEGIN
    IF INSERTING THEN
        v_operacao := 'INSERT';
        v_dados_novos := '{"id_livro": ' || :NEW.id_livro || 
                         ', "titulo": "' || :NEW.titulo || 
                         '", "isbn": "' || NVL(:NEW.isbn, 'null') || 
                         '", "quantidade_total": ' || :NEW.quantidade_total || 
                         ', "quantidade_disponivel": ' || :NEW.quantidade_disponivel || '}';
        
        INSERT INTO log_auditoria (id_log, tabela_afetada, operacao, usuario, dadosnovos)
        VALUES (seq_log_auditoria.NEXTVAL, 'LIVROS', v_operacao, USER, v_dados_novos);
        
    ELSIF UPDATING THEN
        v_operacao := 'UPDATE';
        v_dados_antigos := '{"id_livro": ' || :OLD.id_livro || 
                           ', "titulo": "' || :OLD.titulo || 
                           '", "quantidade_disponivel": ' || :OLD.quantidade_disponivel || '}';
        v_dados_novos := '{"id_livro": ' || :NEW.id_livro || 
                         ', "titulo": "' || :NEW.titulo || 
                         '", "quantidade_disponivel": ' || :NEW.quantidade_disponivel || '}';
        
        INSERT INTO log_auditoria (id_log, tabela_afetada, operacao, usuario, dados_antigos, dadosnovos)
        VALUES (seq_log_auditoria.NEXTVAL, 'LIVROS', v_operacao, USER, v_dados_antigos, v_dados_novos);
        
    ELSIF DELETING THEN
        v_operacao := 'DELETE';
        v_dados_antigos := '{"id_livro": ' || :OLD.id_livro || 
                           ', "titulo": "' || :OLD.titulo || 
                           '", "isbn": "' || NVL(:OLD.isbn, 'null') || '}';
        
        INSERT INTO log_auditoria (id_log, tabela_afetada, operacao, usuario, dados_antigos)
        VALUES (seq_log_auditoria.NEXTVAL, 'LIVROS', v_operacao, USER, v_dados_antigos);
    END IF;
END;
/

-- ============================================================================
-- TRIGGER 5: Auditoria de Empréstimos
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_auditoria_emprestimos
AFTER INSERT OR UPDATE ON emprestimos
FOR EACH ROW
DECLARE
    v_operacao VARCHAR2(10);
    v_dados_novos CLOB;
BEGIN
    v_operacao := CASE WHEN INSERTING THEN 'INSERT' ELSE 'UPDATE' END;
    
    v_dados_novos := '{"id_emprestimo": ' || :NEW.id_emprestimo || 
                     ', "id_usuario": ' || :NEW.id_usuario || 
                     ', "id_livro": ' || :NEW.id_livro || 
                     ', "status": "' || :NEW.status || 
                     '", "data_devolucao_prevista": "' || TO_CHAR(:NEW.data_devolucao_prevista, 'YYYY-MM-DD') || '"}';
    
    INSERT INTO log_auditoria (id_log, tabela_afetada, operacao, usuario, dadosnovos)
    VALUES (seq_log_auditoria.NEXTVAL, 'EMPRESTIMOS', v_operacao, USER, v_dados_novos);
END;
/

-- ============================================================================
-- TRIGGER 6: Trigger de controle - Atualiza status do empréstimo para ATRASADO
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_atualizar_status_atrasado
BEFORE UPDATE ON emprestimos
FOR EACH ROW
DECLARE
BEGIN
    -- Se o empréstimo está ativo e passou da data de devolução prevista
    IF :NEW.status = 'ATIVO' AND :NEW.data_devolucao_prevista < SYSDATE THEN
        :NEW.status := 'ATRASADO';
    END IF;
END;
/

-- ============================================================================
-- TRIGGER 7: Trigger para validar quantidade de livros
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_validar_quantidade_livro
BEFORE INSERT OR UPDATE ON livros
FOR EACH ROW
DECLARE
BEGIN
    -- Garante que quantidade_total seja pelo menos 1
    IF :NEW.quantidade_total < 1 THEN
        :NEW.quantidade_total := 1;
    END IF;
    
    -- Garante que quantidade_disponivel não seja negativa
    IF :NEW.quantidade_disponivel < 0 THEN
        :NEW.quantidade_disponivel := 0;
    END IF;
    
    -- Garante que quantidade_disponivel não exceda quantidade_total
    IF :NEW.quantidade_disponivel > :NEW.quantidade_total THEN
        :NEW.quantidade_disponivel := :NEW.quantidade_total;
    END IF;
END;
/

-- ============================================================================
-- TRIGGER 8: Trigger para validar data de nascimento do autor
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_validar_data_nascimento_autor
BEFORE INSERT OR UPDATE ON autores
FOR EACH ROW
DECLARE
BEGIN
    -- Data de nascimento não pode ser futura
    IF :NEW.data_nascimento > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20001, 'Data de nascimento não pode ser futura!');
    END IF;
    
    -- Data de nascimento não pode ser muito antiga (antes de 1800)
    IF :NEW.data_nascimento < TO_DATE('1800-01-01', 'YYYY-MM-DD') THEN
        RAISE_APPLICATION_ERROR(-20002, 'Data de nascimento inválida!');
    END IF;
END;
/

-- ============================================================================
-- TRIGGER 9: Trigger para validar data de devolução
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_validar_data_devolucao
BEFORE INSERT OR UPDATE ON emprestimos
FOR EACH ROW
DECLARE
BEGIN
    -- Data de devolução prevista não pode ser anterior à data de empréstimo
    IF :NEW.data_devolucao_prevista < :NEW.data_emprestimo THEN
        RAISE_APPLICATION_ERROR(-20003, 'Data de devolução prevista não pode ser anterior ao empréstimo!');
    END IF;
    
    -- Data de devolução real não pode ser anterior à data de empréstimo
    IF :NEW.data_devolucao_real IS NOT NULL AND :NEW.data_devolucao_real < :NEW.data_emprestimo THEN
        RAISE_APPLICATION_ERROR(-20004, 'Data de devolução real não pode ser anterior ao empréstimo!');
    END IF;
END;
/

-- ============================================================================
-- VIEW para consulta de auditoria
-- ============================================================================
CREATE OR REPLACE VIEW vw_log_auditoria AS
SELECT 
    id_log,
    tabela_afetada,
    operacao,
    usuario,
    data_operacao,
    DBMS_LOB.SUBSTR(dados_antigos, 500, 1) AS dados_antigos,
    DBMS_LOB.SUBSTR(dadosnovos, 500, 1) AS dados_novos
FROM log_auditoria
ORDER BY data_operacao DESC;

/

