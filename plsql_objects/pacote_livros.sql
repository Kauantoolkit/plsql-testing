-- ============================================================================
-- Script: pacote_livros.sql
-- Descrição: Package PLSQL para operações com Livros
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- ============================================================================
-- SPECIFICATION (Especificação do Package)
-- ============================================================================
CREATE OR REPLACE PACKAGE pkg_livros AS
    
    -- Procedimentos principais
    PROCEDURE inserir_livro(
        p_titulo IN livros.titulo%TYPE,
        p_isbn IN livros.isbn%TYPE DEFAULT NULL,
        p_ano_publicacao IN livros.ano_publicacao%TYPE DEFAULT NULL,
        p_edicao IN livros.edicao%TYPE DEFAULT NULL,
        p_editora IN livros.editora%TYPE DEFAULT NULL,
        p_quantidade_total IN livros.quantidade_total%TYPE DEFAULT 1,
        p_localizacao IN livros.localizacao%TYPE DEFAULT NULL,
        p_categoria IN livros.categoria%TYPE DEFAULT NULL,
        p_id_autor IN autores.id_autor%TYPE DEFAULT NULL
    );
    
    PROCEDURE atualizar_livro(
        p_id_livro IN livros.id_livro%TYPE,
        p_titulo IN livros.titulo%TYPE,
        p_isbn IN livros.isbn%TYPE,
        p_ano_publicacao IN livros.ano_publicacao%TYPE,
        p_edicao IN livros.edicao%TYPE,
        p_editora IN livros.editora%TYPE,
        p_quantidade_total IN livros.quantidade_total%TYPE,
        p_localizacao IN livros.localizacao%TYPE,
        p_categoria IN livros.categoria%TYPE,
        p_ativo IN livros.ativo%TYPE
    );
    
    PROCEDURE excluir_livro(p_id_livro IN livros.id_livro%TYPE);
    
    -- Procedures para gerenciamento de estoque
    PROCEDURE atualizar_disponibilidade(
        p_id_livro IN livros.id_livro%TYPE,
        p_tipo_operacao IN VARCHAR2 -- 'EMPRESTIMO' ou 'DEVOLUCAO'
    );
    
    -- Funções
    FUNCTION buscar_livro_por_id(p_id_livro IN livros.id_livro%TYPE)
        RETURN VARCHAR2;
    
    FUNCTION buscar_livro_por_titulo(p_titulo IN livros.titulo%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST;
    
    FUNCTION buscar_livro_por_isbn(p_isbn IN livros.isbn%TYPE)
        RETURN VARCHAR2;
    
    FUNCTION listar_livros_disponiveis
        RETURN SYS.ODCIVARCHAR2LIST;
    
    FUNCTION listar_livros_por_categoria(p_categoria IN livros.categoria%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST;
    
    FUNCTION listar_livros_por_autor(p_id_autor IN autores.id_autor%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST;
    
    FUNCTION contar_livros_disponiveis
        RETURN NUMBER;
    
    -- Funções com cursor
    PROCEDURE listar_todos_livros(p_cursor OUT SYS_REFCURSOR);
    
    PROCEDURE buscar_livros_disponiveis_cursor(p_cursor OUT SYS_REFCURSOR);
    
END pkg_livros;
/

-- ============================================================================
-- BODY (Corpo do Package)
-- ============================================================================
CREATE OR REPLACE PACKAGE BODY pkg_livros AS

    -- ============================================
    -- PROCEDURE: Inserir Livro
    -- ============================================
    PROCEDURE inserir_livro(
        p_titulo IN livros.titulo%TYPE,
        p_isbn IN livros.isbn%TYPE DEFAULT NULL,
        p_ano_publicacao IN livros.ano_publicacao%TYPE DEFAULT NULL,
        p_edicao IN livros.edicao%TYPE DEFAULT NULL,
        p_editora IN livros.editora%TYPE DEFAULT NULL,
        p_quantidade_total IN livros.quantidade_total%TYPE DEFAULT 1,
        p_localizacao IN livros.localizacao%TYPE DEFAULT NULL,
        p_categoria IN livros.categoria%TYPE DEFAULT NULL,
        p_id_autor IN autores.id_autor%TYPE DEFAULT NULL
    ) IS
        v_id_livro NUMBER;
    BEGIN
        -- Inserir o livro
        INSERT INTO livros (
            id_livro, titulo, isbn, ano_publicacao, edicao, editora,
            quantidade_total, quantidade_disponivel, localizacao, categoria
        ) VALUES (
            seq_livros.NEXTVAL, p_titulo, p_isbn, p_ano_publicacao, p_edicao, p_editora,
            p_quantidade_total, p_quantidade_total, p_localizacao, p_categoria
        )
        RETURNING id_livro INTO v_id_livro;
        
        -- Se foi fornecido autor, criar o relacionamento
        IF p_id_autor IS NOT NULL THEN
            INSERT INTO livros_autores (id_livro, id_autor)
            VALUES (v_id_livro, p_id_autor);
        END IF;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Livro inserido com sucesso! ID: ' || v_id_livro);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Erro ao inserir livro: ' || SQLERRM);
            RAISE;
    END inserir_livro;
    
    -- ============================================
    -- PROCEDURE: Atualizar Livro
    -- ============================================
    PROCEDURE atualizar_livro(
        p_id_livro IN livros.id_livro%TYPE,
        p_titulo IN livros.titulo%TYPE,
        p_isbn IN livros.isbn%TYPE,
        p_ano_publicacao IN livros.ano_publicacao%TYPE,
        p_edicao IN livros.edicao%TYPE,
        p_editora IN livros.editora%TYPE,
        p_quantidade_total IN livros.quantidade_total%TYPE,
        p_localizacao IN livros.localizacao%TYPE,
        p_categoria IN livros.categoria%TYPE,
        p_ativo IN livros.ativo%TYPE
    ) IS
        v_linhas_afetadas NUMBER;
    BEGIN
        UPDATE livros
        SET titulo = p_titulo,
            isbn = p_isbn,
            ano_publicacao = p_ano_publicacao,
            edicao = p_edicao,
            editora = p_editora,
            quantidade_total = p_quantidade_total,
            localizacao = p_localizacao,
            categoria = p_categoria,
            ativo = p_ativo
        WHERE id_livro = p_id_livro;
        
        v_linhas_afetadas := SQL%ROWCOUNT;
        
        IF v_linhas_afetadas = 0 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Livro não encontrado com ID: ' || p_id_livro);
        END IF;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Livro atualizado com sucesso!');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Erro ao atualizar livro: ' || SQLERRM);
            RAISE;
    END atualizar_livro;
    
    -- ============================================
    -- PROCEDURE: Excluir Livro
    -- ============================================
    PROCEDURE excluir_livro(p_id_livro IN livros.id_livro%TYPE) IS
        v_linhas_afetadas NUMBER;
    BEGIN
        DELETE FROM livros WHERE id_livro = p_id_livro;
        v_linhas_afetadas := SQL%ROWCOUNT;
        
        IF v_linhas_afetadas = 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'Livro não encontrado com ID: ' || p_id_livro);
        END IF;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Livro excluído com sucesso!');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Erro ao excluir livro: ' || SQLERRM);
            RAISE;
    END excluir_livro;
    
    -- ============================================
    -- PROCEDURE: Atualizar Disponibilidade
    -- ============================================
    PROCEDURE atualizar_disponibilidade(
        p_id_livro IN livros.id_livro%TYPE,
        p_tipo_operacao IN VARCHAR2
    ) IS
    BEGIN
        IF p_tipo_operacao = 'EMPRESTIMO' THEN
            UPDATE livros
            SET quantidade_disponivel = quantidade_disponivel - 1
            WHERE id_livro = p_id_livro AND quantidade_disponivel > 0;
            
        ELSIF p_tipo_operacao = 'DEVOLUCAO' THEN
            UPDATE livros
            SET quantidade_disponivel = quantidade_disponivel + 1
            WHERE id_livro = p_id_livro AND quantidade_disponivel < quantidade_total;
        END IF;
        
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END atualizar_disponibilidade;
    
    -- ============================================
    -- FUNCTION: Buscar Livro por ID
    -- ============================================
    FUNCTION buscar_livro_por_id(p_id_livro IN livros.id_livro%TYPE)
        RETURN VARCHAR2 IS
        v_resultado VARCHAR2(1000);
    BEGIN
        SELECT id_livro || '|' || titulo || '|' || isbn || '|' || 
               NVL(editora, 'N/A') || '|' || quantidade_disponivel || '/' || quantidade_total
        INTO v_resultado
        FROM livros
        WHERE id_livro = p_id_livro;
        
        RETURN v_resultado;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END buscar_livro_por_id;
    
    -- ============================================
    -- FUNCTION: Buscar Livro por Título
    -- ============================================
    FUNCTION buscar_livro_por_titulo(p_titulo IN livros.titulo%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST IS
        v_resultado SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();
        v_contador NUMBER := 0;
    BEGIN
        FOR rec IN (
            SELECT id_livro, titulo, isbn, quantidade_disponivel
            FROM livros
            WHERE UPPER(titulo) LIKE '%' || UPPER(p_titulo) || '%'
            ORDER BY titulo
        ) LOOP
            v_contador := v_contador + 1;
            v_resultado.EXTEND;
            v_resultado(v_contador) := rec.id_livro || '|' || rec.titulo || '|' || 
                                       rec.isbn || '|' || rec.quantidade_disponivel;
        END LOOP;
        
        RETURN v_resultado;
    END buscar_livro_por_titulo;
    
    -- ============================================
    -- FUNCTION: Buscar Livro por ISBN
    -- ============================================
    FUNCTION buscar_livro_por_isbn(p_isbn IN livros.isbn%TYPE)
        RETURN VARCHAR2 IS
        v_resultado VARCHAR2(1000);
    BEGIN
        SELECT id_livro || '|' || titulo || '|' || isbn || '|' || quantidade_disponivel
        INTO v_resultado
        FROM livros
        WHERE isbn = p_isbn;
        
        RETURN v_resultado;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END buscar_livro_por_isbn;
    
    -- ============================================
    -- FUNCTION: Listar Livros Disponíveis
    -- ============================================
    FUNCTION listar_livros_disponiveis
        RETURN SYS.ODCIVARCHAR2LIST IS
        v_resultado SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();
        v_contador NUMBER := 0;
    BEGIN
        FOR rec IN (
            SELECT id_livro, titulo, isbn, quantidade_disponivel
            FROM livros
            WHERE quantidade_disponivel > 0 AND ativo = 1
            ORDER BY titulo
        ) LOOP
            v_contador := v_contador + 1;
            v_resultado.EXTEND;
            v_resultado(v_contador) := rec.id_livro || '|' || rec.titulo || '|' || 
                                       rec.isbn || '|' || rec.quantidade_disponivel;
        END LOOP;
        
        RETURN v_resultado;
    END listar_livros_disponiveis;
    
    -- ============================================
    -- FUNCTION: Listar Livros por Categoria
    -- ============================================
    FUNCTION listar_livros_por_categoria(p_categoria IN livros.categoria%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST IS
        v_resultado SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();
        v_contador NUMBER := 0;
    BEGIN
        FOR rec IN (
            SELECT id_livro, titulo, categoria, quantidade_disponivel
            FROM livros
            WHERE UPPER(categoria) = UPPER(p_categoria) AND ativo = 1
            ORDER BY titulo
        ) LOOP
            v_contador := v_contador + 1;
            v_resultado.EXTEND;
            v_resultado(v_contador) := rec.id_livro || '|' || rec.titulo || '|' || 
                                       rec.categoria || '|' || rec.quantidade_disponivel;
        END LOOP;
        
        RETURN v_resultado;
    END listar_livros_por_categoria;
    
    -- ============================================
    -- FUNCTION: Listar Livros por Autor
    -- ============================================
    FUNCTION listar_livros_por_autor(p_id_autor IN autores.id_autor%TYPE)
        RETURN SYS.ODCIVARCHAR2LIST IS
        v_resultado SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST();
        v_contador NUMBER := 0;
    BEGIN
        FOR rec IN (
            SELECT l.id_livro, l.titulo, l.isbn, l.quantidade_disponivel
            FROM livros l
            JOIN livros_autores la ON l.id_livro = la.id_livro
            WHERE la.id_autor = p_id_autor AND l.ativo = 1
            ORDER BY l.titulo
        ) LOOP
            v_contador := v_contador + 1;
            v_resultado.EXTEND;
            v_resultado(v_contador) := rec.id_livro || '|' || rec.titulo || '|' || 
                                       rec.isbn || '|' || rec.quantidade_disponivel;
        END LOOP;
        
        RETURN v_resultado;
    END listar_livros_por_autor;
    
    -- ============================================
    -- FUNCTION: Contar Livros Disponíveis
    -- ============================================
    FUNCTION contar_livros_disponiveis
        RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_total FROM livros WHERE quantidade_disponivel > 0;
        RETURN v_total;
    END contar_livros_disponiveis;
    
    -- ============================================
    -- PROCEDURE: Listar Todos os Livros (Cursor)
    -- ============================================
    PROCEDURE listar_todos_livros(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT l.id_livro, l.titulo, l.isbn, l.ano_publicacao, l.editora,
                   l.quantidade_total, l.quantidade_disponivel, l.categoria, l.localizacao,
                   l.ativo
            FROM livros l
            ORDER BY l.titulo;
    END listar_todos_livros;
    
    -- ============================================
    -- PROCEDURE: Buscar Livros Disponíveis (Cursor)
    -- ============================================
    PROCEDURE buscar_livros_disponiveis_cursor(p_cursor OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT l.id_livro, l.titulo, l.isbn, l.editora, l.quantidade_disponivel
            FROM livros l
            WHERE l.quantidade_disponivel > 0 AND l.ativo = 1
            ORDER BY l.titulo;
    END buscar_livros_disponiveis_cursor;
    
END pkg_livros;
/

/*
-- Testes
SET SERVEROUTPUT ON

-- Teste inserir livro
EXEC pkg_livros.inserir_livro(
    p_titulo => 'Novo Livro',
    p_isbn => '978-85-123-456-7',
    p_ano_publicacao => 2024,
    p_edicao => '1ª',
    p_editora => 'Editora Nova',
    p_quantidade_total => 3,
    p_localizacao => 'B-01-01',
    p_categoria => 'Tecnologia'
);

-- Teste listar livros disponíveis
DECLARE
    v_lista SYS.ODCIVARCHAR2LIST;
BEGIN
    v_lista := pkg_livros.listar_livros_disponiveis();
    FOR i IN 1..v_lista.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE(v_lista(i));
    END LOOP;
END;
/
*/

