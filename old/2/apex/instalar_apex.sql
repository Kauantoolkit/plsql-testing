-- ============================================================================
-- Script: instalar_apex.sql
-- Descrição: Script para preparar o banco para aplicação APEX
--              Cria views e funções auxiliares para interface web
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

SET ECHO ON
SET FEEDBACK ON

PROMPT ========================================
PROMPT Preparando banco para APEX
PROMPT ========================================

-- View para Dashboard - Estatísticas Gerais
CREATE OR REPLACE VIEW vw_dashboard AS
SELECT 
    (SELECT COUNT(*) FROM livros WHERE ativo = 1) as total_livros,
    (SELECT COUNT(*) FROM autores WHERE ativo = 1) as total_autores,
    (SELECT COUNT(*) FROM usuarios WHERE ativo = 1) as total_usuarios,
    (SELECT COUNT(*) FROM emprestimos WHERE status = 'ATIVO') as emprestimos_ativos,
    (SELECT COUNT(*) FROM emprestimos WHERE status = 'ATRASHADO') as atrasados,
    (SELECT COUNT(*) FROM emprestimos WHERE status = 'DEVOLVIDO') as devolvidos
FROM DUAL;

-- View para listar Autores (para Combo/Lov)
CREATE OR REPLACE VIEW vw_lista_autores AS
SELECT id_autor, nome, nacionalidade 
FROM autores 
WHERE ativo = 1 
ORDER BY nome;

-- View para listar Livros disponíveis
CREATE OR REPLACE VIEW vw_livros_disponiveis AS
SELECT 
    l.id_livro,
    l.titulo,
    l.isbn,
    l.ano_publicacao,
    l.editora,
    l.categoria,
    l.quantidade_disponivel,
    l.quantidade_total,
    (SELECT LISTAGG(a.nome, ', ') WITHIN GROUP (ORDER BY a.nome) 
     FROM livros_autores la 
     JOIN autores a ON la.id_autor = a.id_autor 
     WHERE la.id_livro = l.id_livro) as autores
FROM livros l
WHERE l.ativo = 1;

-- View para Empréstimos Ativos
CREATE OR REPLACE VIEW vw_emprestimos_ativos AS
SELECT 
    e.id_emprestimo,
    u.nome as nome_usuario,
    l.titulo as titulo_livro,
    e.data_emprestimo,
    e.data_devolucao_prevista,
    e.status,
    TRUNC(e.data_devolucao_prevista - SYSDATE) as dias_restantes,
    CASE 
        WHEN e.status = 'ATRASHADO' THEN TRUNC(SYSDATE - e.data_devolucao_prevista)
        WHEN e.data_devolucao_prevista < SYSDATE THEN TRUNC(SYSDATE - e.data_devolucao_prevista)
        ELSE 0
    END as dias_atraso
FROM emprestimos e
JOIN usuarios u ON e.id_usuario = u.id_usuario
JOIN livros l ON e.id_livro = l.id_livro
WHERE e.status IN ('ATIVO', 'ATRASHADO');

-- View para Histórico de Empréstimos
CREATE OR REPLACE VIEW vw_historico_emprestimos AS
SELECT 
    e.id_emprestimo,
    u.nome as nome_usuario,
    l.titulo as titulo_livro,
    e.data_emprestimo,
    e.data_devolucao_prevista,
    e.data_devolucao_real,
    e.status,
    CASE 
        WHEN e.data_devolucao_real IS NOT NULL AND e.data_devolucao_real > e.data_devolucao_prevista 
        THEN e.data_devolucao_real - e.data_devolucao_prevista
        ELSE 0
    END as dias_atraso
FROM emprestimos e
JOIN usuarios u ON e.id_usuario = u.id_usuario
JOIN livros l ON e.id_livro = l.id_livro
ORDER BY e.data_emprestimo DESC;

-- Procedure para realizar Empréstimo (API)
CREATE OR REPLACE PROCEDURE sp_realizar_emprestimo(
    p_id_usuario IN NUMBER,
    p_id_livro IN NUMBER,
    p_dias_emprestimo IN NUMBER DEFAULT 7,
    p_resultado OUT VARCHAR2,
    p_id_emprestimo OUT NUMBER
)
IS
    v_qtde_disponivel NUMBER;
    v_tipo_usuario VARCHAR2(20);
    v_emprestimos_atuais NUMBER;
    v_max_emprestimos NUMBER;
BEGIN
    -- Verifica quantidade disponível do livro
    SELECT quantidade_disponivel INTO v_qtde_disponivel 
    FROM livros WHERE id_livro = p_id_livro;
    
    IF v_qtde_disponivel <= 0 THEN
        p_resultado := 'ERRO: Livro não disponível!';
        RETURN;
    END IF;
    
    -- Verifica tipo de usuário e limite de empréstimos
    SELECT tipo_usuario INTO v_tipo_usuario 
    FROM usuarios WHERE id_usuario = p_id_usuario;
    
    -- Define limite conforme tipo
    CASE v_tipo_usuario
        WHEN 'PROFESSOR' THEN v_max_emprestimos := 5;
        WHEN 'ALUNO' THEN v_max_emprestimos := 3;
        WHEN 'FUNCIONARIO' THEN v_max_emprestimos := 3;
        ELSE v_max_emprestimos := 2;
    END CASE;
    
    -- Conta empréstimos ativos
    SELECT COUNT(*) INTO v_emprestimos_atuais 
    FROM emprestimos 
    WHERE id_usuario = p_id_usuario AND status = 'ATIVO';
    
    IF v_emprestimos_atuais >= v_max_emprestimos THEN
        p_resultado := 'ERRO: Limite de empréstimos atingido!';
        RETURN;
    END IF;
    
    -- Gera ID do empréstimo
    SELECT seq_emprestimos.NEXTVAL INTO p_id_emprestimo FROM DUAL;
    
    -- Insere empréstimo
    INSERT INTO emprestimos (
        id_emprestimo, id_usuario, id_livro,
        data_emprestimo, data_devolucao_prevista, status
    ) VALUES (
        p_id_emprestimo, p_id_usuario, p_id_livro,
        SYSDATE, SYSDATE + p_dias_emprestimo, 'ATIVO'
    );
    
    -- Atualiza quantidade disponível
    UPDATE livros SET quantidade_disponivel = quantidade_disponivel - 1
    WHERE id_livro = p_id_livro;
    
    COMMIT;
    p_resultado := 'SUCESSO: Empréstimo realizado!';
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        p_resultado := 'ERRO: ' || SQLERRM;
END;
/

-- Procedure para realizar Devolução
CREATE OR REPLACE PROCEDURE sp_realizar_devolucao(
    p_id_emprestimo IN NUMBER,
    p_resultado OUT VARCHAR2
)
IS
    v_id_livro NUMBER;
    v_status VARCHAR2(20);
BEGIN
    -- Verifica status do empréstimo
    SELECT status, id_livro INTO v_status, v_id_livro
    FROM emprestimos WHERE id_emprestimo = p_id_emprestimo;
    
    IF v_status = 'DEVOLVIDO' THEN
        p_resultado := 'ERRO: Livro já foi devolvido!';
        RETURN;
    END IF;
    
    -- Atualiza Empréstimo
    UPDATE emprestimos 
    SET status = 'DEVOLVIDO', 
        data_devolucao_real = SYSDATE 
    WHERE id_emprestimo = p_id_emprestimo;
    
    -- Atualiza quantidade disponível
    UPDATE livros SET quantidade_disponivel = quantidade_disponivel + 1
    WHERE id_livro = v_id_livro;
    
    COMMIT;
    p_resultado := 'SUCESSO: Devolução realizada!';
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        p_resultado := 'ERRO: ' || SQLERRM;
END;
/

-- Function para buscar livros (similar a LIKE)
CREATE OR REPLACE FUNCTION fn_buscar_livros(p_termo VARCHAR2)
RETURN SYS.ODCIVARCHAR2LIST
IS
    v_result SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();
BEGIN
    FOR rec IN (
        SELECT titulo FROM livros 
        WHERE UPPER(titulo) LIKE '%' || UPPER(p_termo) || '%'
        AND ativo = 1
        ORDER BY titulo
    ) LOOP
        v_result.EXTEND;
        v_result(v_result.LAST) := rec.titulo;
    END LOOP;
    
    RETURN v_result;
END;
/

PROMPT ========================================
PROMPT Views e Procedures criadas com sucesso!
PROMPT ========================================

PROMPT 
PROMPT Agora você pode usar o APEX:
PROMPT 1. Acesse o APEX (http://localhost:8080/apex)
PROMPT 2. Faça login
PROMPT 3. Vá em SQL Workshop > Object Browser para ver as views
PROMPT 4. Crie uma nova aplicação usando o Application Builder
PROMPT 

EXIT;

