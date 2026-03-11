-- ============================================================================
-- Script: pacote_autores.sql
-- Descrição: Package PLSQL para operações com Autores
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- ============================================================================
-- SPECIFICATION (Especificação do Package)
-- ============================================================================
CREATE OR REPLACE PACKAGE pkg_autores AS
    -- Procedimentos
    PROCEDURE inserir_autor(
        p_nome IN autores.nome%TYPE,
        p_nacionalidade IN autores.nacionalidade%TYPE DEFAULT NULL,
        p_data_nascimento IN autores.data_nascimento%TYPE DEFAULT NULL,
        p_biografia IN autores.biografia%TYPE DEFAULT NULL
    );
    
    PROCEDURE atualizar_autor(
        p_id_autor IN autores.id_autor%TYPE,
        p_nome IN autores.nome%TYPE,
        p_nacionalidade IN autores.nacionalidade%TYPE,
        p_data_nascimento IN autores.data_nascimento%TYPE,
        p_biografia IN autores.biografia%TYPE,
        p_ativo IN autores.ativo%TYPE
    );
    
    PROCEDURE excluir_autor(p_id_autor IN autores.id_autor%TYPE);
    
    -- Funções
    FUNCTION buscar_autor_por_id(p_id_autor IN autores.id_autor%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST;
    
    FUNCTION buscar_autor_por_nome(p_nome IN autores.nome%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST;
    
    FUNCTION listar_todos_autores
        RETURN SYS.ODCIVARCHAR2LIST;
    
    FUNCTION contar_autores
        RETURN NUMBER;
        
    -- Procedure para listar todos os autores (cursor explícito)
    PROCEDURE listar_autores_ativos(p_cursor OUT SYS_REFCURSOR);
    
END pkg_autores;
/

-- ============================================================================
-- BODY (Corpo do Package)
-- ============================================================================
CREATE OR REPLACE PACKAGE BODY pkg_autores AS

    -- Variável privada para armazenar mensagens
    v_mensagem VARCHAR2(500);
    
    -- ============================================
    -- PROCEDURE: Inserir Autor
    -- ============================================
    PROCEDURE inserir_autor(
        p_nome IN autores.nome%TYPE,
        p_nacionalidade IN autores.nacionalidade%TYPE DEFAULT NULL,
        p_data_nascimento IN autores.data_nascimento%TYPE DEFAULT NULL,
        p_biografia IN autores.biografia%TYPE DEFAULT NULL
    ) IS
    BEGIN
        INSERT INTO autores (id_autor, nome, nacionalidade, data_nascimento, biografia)
        VALUES (seq_autores.NEXTVAL, p_nome, p_nacionalidade, p_data_nascimento, p_biografia);
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Autor inserido com sucesso!');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Erro ao inserir autor: ' || SQLERRM);
            RAISE;
    END inserir_autor;
    
    -- ============================================
    -- PROCEDURE: Atualizar Autor
    -- ============================================
    PROCEDURE atualizar_autor(
        p_id_autor IN autores.id_autor%TYPE,
        p_nome IN autores.nome%TYPE,
        p_nacionalidade IN autores.nacionalidade%TYPE,
        p_data_nascimento IN autores.data_nascimento%TYPE,
        p_biografia IN autores.biografia%TYPE,
        p_ativo IN autores.ativo%TYPE
    ) IS
        v_linhas_afetadas NUMBER;
    BEGIN
        UPDATE autores
        SET nome = p_nome,
            nacionalidade = p_nacionalidade,
            data_nascimento = p_data_nascimento,
            biografia = p_biografia,
            ativo = p_ativo
        WHERE id_autor = p_id_autor;
        
        v_linhas_afetadas := SQL%ROWCOUNT;
        
        IF v_linhas_afetadas = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Autor não encontrado com ID: ' || p_id_autor);
        END IF;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Autor atualizado com sucesso!');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Erro ao atualizar autor: ' || SQLERRM);
            RAISE;
    END atualizar_autor;
    
    -- ============================================
    -- PROCEDURE: Excluir Autor
    -- ============================================
    PROCEDURE excluir_autor(p_id_autor IN autores.id_autor%TYPE) IS
        v_linhas_afetadas NUMBER;
    BEGIN
        DELETE FROM autores WHERE id_autor = p_id_autor;
        v_linhas_afetadas := SQL%ROWCOUNT;
        
        IF v_linhas_afetadas = 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'Autor não encontrado com ID: ' || p_id_autor);
               COMMIT;
        END IF;
        
 DBMS_OUTPUT.PUT_LINE('Autor excluído com sucesso!');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Erro ao excluir autor: ' || SQLERRM);
            RAISE;
    END excluir_autor;
    
    -- ============================================
    -- FUNCTION: Buscar Autor por ID
    -- Retorna lista de valores em formato de array
    -- ============================================
    FUNCTION buscar_autor_por_id(p_id_autor IN autores.id_autor%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST IS
        v_resultado SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();
        v_contador NUMBER := 0;
    BEGIN
        FOR rec IN (SELECT id_autor, nome, nacionalidade, data_nascimento 
                    FROM autores WHERE id_autor = p_id_autor) LOOP
            v_contador := v_contador + 1;
            v_resultado.EXTEND;
            v_resultado(v_contador) := rec.id_autor || '|' || rec.nome || '|' || 
                                       rec.nacionalidade || '|' || TO_CHAR(rec.data_nascimento, 'YYYY-MM-DD');
        END LOOP;
        
        RETURN v_resultado;
    END buscar_autor_por_id;
    
    -- ============================================
    -- FUNCTION: Buscar Autor por Nome
    -- Retorna lista de autores que contenham o nome
    -- ============================================
    FUNCTION buscar_autor_por_nome(p_nome IN autores.nome%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST IS
        v_resultado SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();
        v_contador NUMBER := 0;
    BEGIN
        FOR rec IN (SELECT id_autor, nome, nacionalidade
                    FROM autores 
                    WHERE UPPER(nome) LIKE '%' || UPPER(p_nome) || '%') LOOP
            v_contador := v_contador + 1;
            v_resultado.EXTEND;
            v_resultado(v_contador) := rec.id_autor || '|' || rec.nome || '|' || rec.nacionalidade;
        END LOOP;
        
        RETURN v_resultado;
    END buscar_autor_por_nome;
    
    -- ============================================
    -- FUNCTION: Listar Todos os Autores
    -- ============================================
    FUNCTION listar_todos_autores
        RETURN SYS.ODCIVARCHAR2LIST IS
        v_resultado SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();
        v_contador NUMBER := 0;
    BEGIN
        FOR rec IN (SELECT id_autor, nome, nacionalidade FROM autores ORDER BY nome) LOOP
            v_contador := v_contador + 1;
            v_resultado.EXTEND;
            v_resultado(v_contador) := rec.id_autor || '|' || rec.nome || '|' || rec.nacionalidade;
        END LOOP;
        
        RETURN v_resultado;
    END listar_todos_autores;
    
    -- ============================================
    -- FUNCTION: Contar Autores
    -- ============================================
    FUNCTION contar_autores
        RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_total FROM autores;
        RETURN v_total;
    END contar_autores;
    
    -- ============================================
    -- PROCEDURE: Listar Autores Ativos (com cursor)
    -- ============================================
    PROCEDURE listar_autores_ativos(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT id_autor, nome, nacionalidade, data_nascimento, biografia
            FROM autores
            WHERE ativo = 1
            ORDER BY nome;
    END listar_autores_ativos;
    
END pkg_autores;
/

-- Grant de execução (opcional)
-- GRANT EXECUTE ON pkg_autores TO PUBLIC;

-- Testes
/*
SET SERVEROUTPUT ON

-- Teste inserir autor
EXEC pkg_autores.inserir_autor('Novo Autor', 'Brasileira', TO_DATE('1990-01-01', 'YYYY-MM-DD'), 'Biografia do autor');

-- Teste listar autores
DECLARE
    v_lista SYS.ODCIVARCHAR2LIST;
BEGIN
    v_lista := pkg_autores.listar_todos_autores();
    FOR i IN 1..v_lista.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE(v_lista(i));
    END LOOP;
END;
/

-- Teste função contar
SELECT pkg_autores.contar_autores() FROM DUAL;
*/

