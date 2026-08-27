-- ============================================================================
-- Script: pacote_emprestimos.sql
-- Descrição: Package PLSQL para operações com Empréstimos
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- ============================================================================
-- SPECIFICATION (Especificação do Package)
-- ============================================================================
CREATE OR REPLACE PACKAGE pkg_emprestimos AS

    -- Constantes de autenticação
    -- Adicionar parâmetro token em todas procedures públicas futuramente
    

    -- Constantes
    DIAS_PRAZO_ALUNO CONSTANT NUMBER := 7;
    DIAS_PRAZO_PROFESSOR CONSTANT NUMBER := 14;
    DIAS_PRAZO_FUNCIONARIO CONSTANT NUMBER := 7;
    VALOR_MULTA_DIA CONSTANT NUMBER := 1.00;
    
    -- Procedimentos principais
    PROCEDURE registrar_emprestimo(
        p_id_usuario IN emprestimos.id_usuario%TYPE,
        p_id_livro IN emprestimos.id_livro%TYPE,
        p_observacoes IN emprestimos.observacoes%TYPE DEFAULT NULL
    );
    
    PROCEDURE registrar_devolucao(
        p_id_emprestimo IN emprestimos.id_emprestimo%TYPE,
        p_observacoes IN emprestimos.observacoes%TYPE DEFAULT NULL
    );
    
    PROCEDURE renovar_emprestimo(
        p_id_emprestimo IN emprestimos.id_emprestimo%TYPE,
        p_dias_adicionais IN NUMBER DEFAULT NULL
    );
    
    -- Procedures de consulta
    PROCEDURE listar_emprestimos_ativos(p_cursor OUT SYS_REFCURSOR);
    
    PROCEDURE listar_emprestimos_atrasados(p_cursor OUT SYS_REFCURSOR);
    
    PROCEDURE listar_historico_usuario(
        p_id_usuario IN emprestimos.id_usuario%TYPE,
        p_cursor OUT SYS_REFCURSOR
    );
    
    -- Funções
    FUNCTION calcular_multa_atraso(p_id_emprestimo IN emprestimos.id_emprestimo%TYPE)
        RETURN NUMBER;
    
    FUNCTION verificar_disponibilidade_livro(p_id_livro IN livros.id_livro%TYPE)
        RETURN BOOLEAN;
    
    FUNCTION verificar_emprestimo_ativo(
        p_id_usuario IN emprestimos.id_usuario%TYPE,
        p_id_livro IN emprestimos.id_livro%TYPE
    ) RETURN BOOLEAN;
    
    FUNCTION get_prazo_emprestimo(p_tipo_usuario IN usuarios.tipo_usuario%TYPE)
        RETURN NUMBER;
        
    FUNCTION total_emprestimos_ativos
        RETURN NUMBER;
    
    FUNCTION total_emprestimos_atrasados
        RETURN NUMBER;

END pkg_emprestimos;
/

-- ============================================================================
-- BODY (Corpo do Package)
-- ============================================================================
CREATE OR REPLACE PACKAGE BODY pkg_emprestimos AS

    -- ============================================
    -- FUNCTION: Obter prazo de empréstimo por tipo
    -- ============================================
    FUNCTION get_prazo_emprestimo(p_tipo_usuario IN usuarios.tipo_usuario%TYPE)
        RETURN NUMBER IS
    BEGIN
        CASE p_tipo_usuario
            WHEN 'PROFESSOR' THEN RETURN DIAS_PRAZO_PROFESSOR;
            WHEN 'FUNCIONARIO' THEN RETURN DIAS_PRAZO_FUNCIONARIO;
            ELSE RETURN DIAS_PRAZO_ALUNO;
        END CASE;
    END get_prazo_emprestimo;
    
    -- ============================================
    -- FUNCTION: Verificar disponibilidade do livro
    -- ============================================
    FUNCTION verificar_disponibilidade_livro(p_id_livro IN livros.id_livro%TYPE)
        RETURN BOOLEAN IS
        v_quantidade NUMBER;
    BEGIN
        SELECT quantidade_disponivel INTO v_quantidade
        FROM livros
        WHERE id_livro = p_id_livro;
        
        RETURN (v_quantidade > 0);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN FALSE;
    END verificar_disponibilidade_livro;
    
    -- ============================================
    -- FUNCTION: Verificar se usuário tem empréstimo ativo
    -- ============================================
    FUNCTION verificar_emprestimo_ativo(
        p_id_usuario IN emprestimos.id_usuario%TYPE,
        p_id_livro IN emprestimos.id_livro%TYPE
    ) RETURN BOOLEAN IS
        v_existe NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_existe
        FROM emprestimos
        WHERE id_usuario = p_id_usuario
          AND id_livro = p_id_livro
          AND status = 'ATIVO';
        
        RETURN (v_existe > 0);
    END verificar_emprestimo_ativo;
    
    -- ============================================
    -- PROCEDURE: Registrar Empréstimo
    -- ============================================
    PROCEDURE registrar_emprestimo(
        p_id_usuario IN emprestimos.id_usuario%TYPE,
        p_id_livro IN emprestimos.id_livro%TYPE,
        p_observacoes IN emprestimos.observacoes%TYPE DEFAULT NULL
    ) IS
        v_tipo_usuario usuarios.tipo_usuario%TYPE;
        v_prazo NUMBER;
        v_disponivel BOOLEAN;
        v_emprestimo_ativo BOOLEAN;
    BEGIN
-- ============================================
-- AUTENTICAÇÃO RBAC - Apenas usuários autenticados
-- ============================================
        -- DECLARE
            -- v_usuario_id NUMBER := pkg_autenticacao.validar_token(NULL); -- Implementar token param
        -- BEGIN
            -- IF NOT pkg_autorizacao.tem_permissao(v_usuario_id, pkg_autorizacao.PEMISSAO_EMPRESTIMOS_CRUD) THEN
                -- RAISE_APPLICATION_ERROR(-20020, 'Acesso negado. Permissão EMPRESTIMOS_CRUD necessária.');
            -- END IF;
        -- END;

        -- Verificar se o livro está disponível
        v_disponivel := verificar_disponibilidade_livro(p_id_livro);
        IF NOT v_disponivel THEN
            RAISE_APPLICATION_ERROR(-20010, 'Livro não disponível para empréstimo!');
        END IF;
        
        -- Verificar se usuário já tem empréstimo ativo deste livro
        v_emprestimo_ativo := verificar_emprestimo_ativo(p_id_usuario, p_id_livro);
        IF v_emprestimo_ativo THEN
            RAISE_APPLICATION_ERROR(-20011, 'Usuário já possui empréstimo ativo deste livro!');
        END IF;
        
        -- Obter tipo de usuário e prazo
        SELECT tipo_usuario INTO v_tipo_usuario
        FROM usuarios
        WHERE id_usuario = p_id_usuario;
        
        v_prazo := get_prazo_emprestimo(v_tipo_usuario);
        
        -- Inserir o empréstimo
        INSERT INTO emprestimos (
            id_emprestimo, id_usuario, id_livro,
            data_emprestimo, data_devolucao_prevista,
            status, observacoes
        ) VALUES (
            seq_emprestimos.NEXTVAL, p_id_usuario, p_id_livro,
            SYSDATE, SYSDATE + v_prazo,
            'ATIVO', p_observacoes
        );
        
        -- Atualizar quantidade disponível do livro
        UPDATE livros
        SET quantidade_disponivel = quantidade_disponivel - 1
        WHERE id_livro = p_id_livro;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Empréstimo registrado com sucesso! Prazo: ' || v_prazo || ' dias');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20012, 'Usuário não encontrado!');
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Erro ao registrar empréstimo: ' || SQLERRM);
            RAISE;
    END registrar_emprestimo;
    
    -- ============================================
    -- PROCEDURE: Registrar Devolução
    -- ============================================
    PROCEDURE registrar_devolucao(
        p_id_emprestimo IN emprestimos.id_emprestimo%TYPE,
        p_observacoes IN emprestimos.observacoes%TYPE DEFAULT NULL
    ) IS
        v_id_livro emprestimos.id_livro%TYPE;
        v_status emprestimos.status%TYPE;
        v_multa NUMBER;
    BEGIN
-- Verificar autorização
        -- DECLARE
            -- v_usuario_id NUMBER := pkg_autenticacao.validar_token(NULL);
        -- BEGIN
            -- IF NOT pkg_autorizacao.tem_permissao(v_usuario_id, pkg_autorizacao.PEMISSAO_EMPRESTIMOS_CRUD) THEN
                -- RAISE_APPLICATION_ERROR(-20021, 'Acesso negado para devolução.');
            -- END IF; 
        -- END;

        -- Verificar se o empréstimo existe e está ativo
        SELECT id_livro, status INTO v_id_livro, v_status
        FROM emprestimos
        WHERE id_emprestimo = p_id_emprestimo;
        
        IF v_status != 'ATIVO' THEN
            RAISE_APPLICATION_ERROR(-20013, 'Empréstimo não está ativo!');
        END IF;
        
        -- Calcular multa se houver atraso
        v_multa := calcular_multa_atraso(p_id_emprestimo);
        
        -- Atualizar o empréstimo
        UPDATE emprestimos
        SET data_devolucao_real = SYSDATE,
            status = 'DEVOLVIDO',
            observacoes = NVL(observacoes, '') || ' | Devolução: ' || 
                         NVL(p_observacoes, '') || 
                         CASE WHEN v_multa > 0 THEN ' | Multa: R$ ' || v_multa ELSE '' END
        WHERE id_emprestimo = p_id_emprestimo;
        
        -- Atualizar quantidade disponível do livro
        UPDATE livros
        SET quantidade_disponivel = quantidade_disponivel + 1
        WHERE id_livro = v_id_livro;
        
        COMMIT;
        
        IF v_multa > 0 THEN
            DBMS_OUTPUT.PUT_LINE('Devolução registrada! Multa por atraso: R$ ' || v_multa);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Devolução registrada com sucesso!');
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20014, 'Empréstimo não encontrado!');
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Erro ao registrar devolução: ' || SQLERRM);
            RAISE;
    END registrar_devolucao;
    
    -- ============================================
    -- PROCEDURE: Renovar Empréstimo
    -- ============================================
    PROCEDURE renovar_emprestimo(
        p_id_emprestimo IN emprestimos.id_emprestimo%TYPE,
        p_dias_adicionais IN NUMBER DEFAULT NULL
    ) IS
        v_status emprestimos.status%TYPE;
        v_usuario usuarios.id_usuario%TYPE;
        v_tipo usuarioS.tipo_usuario%TYPE;
        v_prazo_original NUMBER;
        v_novo_prazo NUMBER;
    BEGIN
        -- Verificar se o empréstimo existe e está ativo
        SELECT status, id_usuario INTO v_status, v_usuario
        FROM emprestimos
        WHERE id_emprestimo = p_id_emprestimo;
        
        IF v_status != 'ATIVO' THEN
            RAISE_APPLICATION_ERROR(-20015, 'Apenas empréstimos ativos podem ser renovados!');
        END IF;
        
        -- Obter tipo de usuário
        SELECT tipo_usuario INTO v_tipo
        FROM usuarios
        WHERE id_usuario = v_usuario;
        
        -- Calcular novo prazo
        v_prazo_original := get_prazo_emprestimo(v_tipo);
        v_novo_prazo := NVL(p_dias_adicionais, v_prazo_original);
        
        -- Atualizar data de devolução
        UPDATE emprestimos
        SET data_devolucao_prevista = SYSDATE + v_novo_prazo,
            observacoes = NVL(observacoes, '') || ' | Renovado em: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD')
        WHERE id_emprestimo = p_id_emprestimo;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Empréstimo renovado! Novo prazo: ' || v_novo_prazo || ' dias');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20016, 'Empréstimo não encontrado!');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END renovar_emprestimo;
    
    -- ============================================
    -- PROCEDURE: Listar Empréstimos Ativos
    -- ============================================
    PROCEDURE listar_emprestimos_ativos(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT e.id_emprestimo, e.id_usuario, u.nome AS nome_usuario,
                   e.id_livro, l.titulo AS titulo_livro,
                   e.data_emprestimo, e.data_devolucao_prevista,
                   e.data_devolucao_prevista - SYSDATE AS dias_restantes
            FROM emprestimos e
            JOIN usuarios u ON e.id_usuario = u.id_usuario
            JOIN livros l ON e.id_livro = l.id_livro
            WHERE e.status = 'ATIVO'
            ORDER BY e.data_devolucao_prevista;
    END listar_emprestimos_ativos;
    
    -- ============================================
    -- PROCEDURE: Listar Empréstimos Atrasados
    -- ============================================
    PROCEDURE listar_emprestimos_atrasados(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT e.id_emprestimo, e.id_usuario, u.nome AS nome_usuario,
                   e.id_livro, l.titulo AS titulo_livro,
                   e.data_emprestimo, e.data_devolucao_prevista,
                   SYSDATE - e.data_devolucao_prevista AS dias_atraso,
                   (SYSDATE - e.data_devolucao_prevista) * VALOR_MULTA_DIA AS multa
            FROM emprestimos e
            JOIN usuarios u ON e.id_usuario = u.id_usuario
            JOIN livros l ON e.id_livro = l.id_livro
            WHERE e.status = 'ATIVO' AND e.data_devolucao_prevista < SYSDATE
            ORDER BY (SYSDATE - e.data_devolucao_prevista) DESC;
    END listar_emprestimos_atrasados;
    
    -- ============================================
    -- PROCEDURE: Listar Histórico de Empréstimos
    -- ============================================
    PROCEDURE listar_historico_usuario(
        p_id_usuario IN emprestimos.id_usuario%TYPE,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT e.id_emprestimo, e.id_livro, l.titulo AS titulo_livro,
                   e.data_emprestimo, e.data_devolucao_prevista,
                   e.data_devolucao_real, e.status,
                   CASE 
                       WHEN e.data_devolucao_real IS NOT NULL AND e.data_devolucao_real > e.data_devolucao_prevista THEN
                           (e.data_devolucao_real - e.data_devolucao_prevista) * VALOR_MULTA_DIA
                       ELSE 0
                   END AS multa
            FROM emprestimos e
            JOIN livros l ON e.id_livro = l.id_livro
            WHERE e.id_usuario = p_id_usuario
            ORDER BY e.data_emprestimo DESC;
    END listar_historico_usuario;
    
    -- ============================================
    -- FUNCTION: Calcular Multa por Atraso
    -- ============================================
    FUNCTION calcular_multa_atraso(p_id_emprestimo IN emprestimos.id_emprestimo%TYPE)
        RETURN NUMBER IS
        v_data_prevista emprestimos.data_devolucao_prevista%TYPE;
        v_dias_atraso NUMBER;
        v_multa NUMBER;
    BEGIN
        SELECT data_devolucao_prevista INTO v_data_prevista
        FROM emprestimos
        WHERE id_emprestimo = p_id_emprestimo;
        
        IF v_data_prevista < SYSDATE THEN
            v_dias_atraso := TRUNC(SYSDATE - v_data_prevista);
            v_multa := v_dias_atraso * VALOR_MULTA_DIA;
        ELSE
            v_multa := 0;
        END IF;
        
        RETURN v_multa;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
    END calcular_multa_atraso;
    
    -- ============================================
    -- FUNCTION: Total de Empréstimos Ativos
    -- ============================================
    FUNCTION total_emprestimos_ativos
        RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_total
        FROM emprestimos
        WHERE status = 'ATIVO';
        
        RETURN v_total;
    END total_emprestimos_ativos;
    
    -- ============================================
    -- FUNCTION: Total de Empréstimos Atrasados
    -- ============================================
    FUNCTION total_emprestimos_atrasados
        RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_total
        FROM emprestimos
        WHERE status = 'ATIVO' AND data_devolucao_prevista < SYSDATE;
        
        RETURN v_total;
    END total_emprestimos_atrasados;

END pkg_emprestimos;
/

/*
-- Testes
SET SERVEROUTPUT ON

-- Teste registrar empréstimo
EXEC pkg_emprestimos.registrar_emprestimo(
    p_id_usuario => 1,
    p_id_livro => 3,
    p_observacoes => 'Empréstimo para estudo'
);

-- Teste listar empréstimos ativos
DECLARE
    v_cursor SYS_REFCURSOR;
    v_id_emprestimo NUMBER;
    v_nome_usuario VARCHAR2(200);
    v_titulo_livro VARCHAR2(300);
    v_dias_restantes NUMBER;
BEGIN
    pkg_emprestimos.listar_emprestimos_ativos(v_cursor);
    LOOP
        FETCH v_cursor INTO v_id_emprestimo, v_nome_usuario, v_titulo_livro, v_dias_restantes;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE('ID: ' || v_id_emprestimo || ' | Usuário: ' || v_nome_usuario || 
                           ' | Livro: ' || v_titulo_livro || ' | Dias restantes: ' || v_dias_restantes);
    END LOOP;
    CLOSE v_cursor;
END;
/

-- Teste calcular multa
SELECT pkg_emprestimos.calcular_multa_atraso(1) FROM DUAL;

-- Teste devolução
EXEC pkg_emprestimos.registrar_devolucao(p_id_emprestimo => 1);
*/

