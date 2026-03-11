-- ============================================================================
-- Script: funcoes_utilitarias.sql
-- Descrição: Funções e procedures utilitárias para o sistema de biblioteca
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- ============================================================================
-- PACKAGE DE FUNÇÕES UTILITÁRIAS
-- ============================================================================
CREATE OR REPLACE PACKAGE pkg_utilidades AS

    -- Funções de manipulação de datas
    FUNCTION dias_entre(p_data1 IN DATE, p_data2 IN DATE) RETURN NUMBER;
    FUNCTION adicionar_dias(p_data IN DATE, p_dias IN NUMBER) RETURN DATE;
    FUNCTION primeiro_dia_mes(p_data IN DATE) RETURN DATE;
    FUNCTION ultimo_dia_mes(p_data IN DATE) RETURN DATE;
    FUNCTION dias_uteis(p_data_inicio IN DATE, p_data_fim IN DATE) RETURN NUMBER;
    
    -- Funções de manipulação de strings
    FUNCTION formatar_cpf(p_cpf IN VARCHAR2) RETURN VARCHAR2;
    FUNCTION formatar_telefone(p_telefone IN VARCHAR2) RETURN VARCHAR2;
    FUNCTION remover_acentos(p_texto IN VARCHAR2) RETURN VARCHAR2;
    FUNCTION maiusculas_sem_acento(p_texto IN VARCHAR2) RETURN VARCHAR2;
    
    -- Funções de validação
    FUNCTION validar_cpf(p_cpf IN VARCHAR2) RETURN BOOLEAN;
    FUNCTION validar_email(p_email IN VARCHAR2) RETURN BOOLEAN;
    
    -- Funções de formatação
    FUNCTION formatar_status(p_status IN VARCHAR2) RETURN VARCHAR2;
    FUNCTION obter_descricao_status(p_status IN VARCHAR2) RETURN VARCHAR2;
    
    -- Funções de sistema
    FUNCTION obter_usuario_banco RETURN VARCHAR2;
    FUNCTION obter_data_servidor RETURN DATE;
    
    -- Procedure de diagnostico
    PROCEDURE verificar_integridade_dados;
    
END pkg_utilidades;
/

-- ============================================================================
-- BODY DO PACKAGE DE UTILIDADES
-- ============================================================================
CREATE OR REPLACE PACKAGE BODY pkg_utilidades AS

    -- ============================================
    -- FUNCTION: Dias entre duas datas
    -- ============================================
    FUNCTION dias_entre(p_data1 IN DATE, p_data2 IN DATE) RETURN NUMBER IS
    BEGIN
        RETURN TRUNC(p_data2 - p_data1);
    END dias_entre;
    
    -- ============================================
    -- FUNCTION: Adicionar dias a uma data
    -- ============================================
    FUNCTION adicionar_dias(p_data IN DATE, p_dias IN NUMBER) RETURN DATE IS
    BEGIN
        RETURN p_data + p_dias;
    END adicionar_dias;
    
    -- ============================================
    -- FUNCTION: Primeiro dia do mês
    -- ============================================
    FUNCTION primeiro_dia_mes(p_data IN DATE) RETURN DATE IS
    BEGIN
        RETURN TRUNC(p_data, 'MM');
    END primeiro_dia_mes;
    
    -- ============================================
    -- FUNCTION: Último dia do mês
    -- ============================================
    FUNCTION ultimo_dia_mes(p_data IN DATE) RETURN DATE IS
    BEGIN
        RETURN LAST_DAY(p_data);
    END ultimo_dia_mes;
    
    -- ============================================
    -- FUNCTION: Dias úteis entre datas (sem weekends)
    -- ============================================
    FUNCTION dias_uteis(p_data_inicio IN DATE, p_data_fim IN DATE) RETURN NUMBER IS
        v_dias NUMBER := 0;
        v_data_atual DATE := p_data_inicio;
    BEGIN
        WHILE v_data_atual <= p_data_fim LOOP
            IF TO_CHAR(v_data_atual, 'DY') NOT IN ('SAT', 'SUN') THEN
                v_dias := v_dias + 1;
            END IF;
            v_data_atual := v_data_atual + 1;
        END LOOP;
        
        RETURN v_dias;
    END dias_uteis;
    
    -- ============================================
    -- FUNCTION: Formatar CPF
    -- ============================================
    FUNCTION formatar_cpf(p_cpf IN VARCHAR2) RETURN VARCHAR2 IS
        v_cpf VARCHAR2(14);
    BEGIN
        v_cpf := TRIM(p_cpf);
        v_cpf := REPLACE(v_cpf, '.', '');
        v_cpf := REPLACE(v_cpf, '-', '');
        
        IF LENGTH(v_cpf) = 11 THEN
            RETURN SUBSTR(v_cpf, 1, 3) || '.' || 
                   SUBSTR(v_cpf, 4, 3) || '.' || 
                   SUBSTR(v_cpf, 7, 3) || '-' || 
                   SUBSTR(v_cpf, 10, 2);
        END IF;
        
        RETURN p_cpf;
    END formatar_cpf;
    
    -- ============================================
    -- FUNCTION: Formatar Telefone
    -- ============================================
    FUNCTION formatar_telefone(p_telefone IN VARCHAR2) RETURN VARCHAR2 IS
        v_telefone VARCHAR2(20);
    BEGIN
        v_telefone := TRIM(p_telefone);
        v_telefone := REPLACE(v_telefone, '(', '');
        v_telefone := REPLACE(v_telefone, ')', '');
        v_telefone := REPLACE(v_telefone, '-', '');
        v_telefone := REPLACE(v_telefone, ' ', '');
        
        IF LENGTH(v_telefone) = 10 THEN
            RETURN '(' || SUBSTR(v_telefone, 1, 2) || ') ' || 
                   SUBSTR(v_telefone, 3, 4) || '-' || 
                   SUBSTR(v_telefone, 7, 4);
        ELSIF LENGTH(v_telefone) = 11 THEN
            RETURN '(' || SUBSTR(v_telefone, 1, 2) || ') ' || 
                   SUBSTR(v_telefone, 3, 5) || '-' || 
                   SUBSTR(v_telefone, 8, 4);
        END IF;
        
        RETURN p_telefone;
    END formatar_telefone;
    
    -- ============================================
    -- FUNCTION: Remover Acentos
    -- ============================================
    FUNCTION remover_acentos(p_texto IN VARCHAR2) RETURN VARCHAR2 IS
        v_texto VARCHAR2(4000) := p_texto;
    BEGIN
        v_texto := REPLACE(v_texto, 'á', 'a');
        v_texto := REPLACE(v_texto, 'à', 'a');
        v_texto := REPLACE(v_texto, 'ã', 'a');
        v_texto := REPLACE(v_texto, 'â', 'a');
        v_texto := REPLACE(v_texto, 'é', 'e');
        v_texto := REPLACE(v_texto, 'è', 'e');
        v_texto := REPLACE(v_texto, 'ê', 'e');
        v_texto := REPLACE(v_texto, 'í', 'i');
        v_texto := REPLACE(v_texto, 'ì', 'i');
        v_texto := REPLACE(v_texto, 'î', 'i');
        v_texto := REPLACE(v_texto, 'ó', 'o');
        v_texto := REPLACE(v_texto, 'ò', 'o');
        v_texto := REPLACE(v_texto, 'õ', 'o');
        v_texto := REPLACE(v_texto, 'ô', 'o');
        v_texto := REPLACE(v_texto, 'ú', 'u');
        v_texto := REPLACE(v_texto, 'ù', 'u');
        v_texto := REPLACE(v_texto, 'û', 'u');
        v_texto := REPLACE(v_texto, 'ç', 'c');
        v_texto := REPLACE(v_texto, 'Á', 'A');
        v_texto := REPLACE(v_texto, 'À', 'A');
        v_texto := REPLACE(v_texto, 'Ã', 'A');
        v_texto := REPLACE(v_texto, 'Â', 'A');
        v_texto := REPLACE(v_texto, 'É', 'E');
        v_texto := REPLACE(v_texto, 'È', 'E');
        v_texto := REPLACE(v_texto, 'Ê', 'E');
        v_texto := REPLACE(v_texto, 'Í', 'I');
        v_texto := REPLACE(v_texto, 'Ì', 'I');
        v_texto := REPLACE(v_texto, 'Î', 'I');
        v_texto := REPLACE(v_texto, 'Ó', 'O');
        v_texto := REPLACE(v_texto, 'Ò', 'O');
        v_texto := REPLACE(v_texto, 'Õ', 'O');
        v_texto := REPLACE(v_texto, 'Ô', 'O');
        v_texto := REPLACE(v_texto, 'Ú', 'U');
        v_texto := REPLACE(v_texto, 'Ù', 'U');
        v_texto := REPLACE(v_texto, 'Û', 'U');
        v_texto := REPLACE(v_texto, 'Ç', 'C');
        
        RETURN v_texto;
    END remover_acentos;
    
    -- ============================================
    -- FUNCTION: Maiúsculas sem acento
    -- ============================================
    FUNCTION maiusculas_sem_acento(p_texto IN VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN UPPER(remover_acentos(p_texto));
    END maiusculas_sem_acento;
    
    -- ============================================
    -- FUNCTION: Validar CPF
    -- ============================================
    FUNCTION validar_cpf(p_cpf IN VARCHAR2) RETURN BOOLEAN IS
        v_cpf VARCHAR2(11);
        v_soma NUMBER;
        v_digito NUMBER;
        v_resultado BOOLEAN := FALSE;
    BEGIN
        -- Remove caracteres não numéricos
        v_cpf := REGEXP_REPLACE(p_cpf, '[^0-9]', '');
        
        -- CPF deve ter 11 dígitos
        IF LENGTH(v_cpf) != 11 THEN
            RETURN FALSE;
        END IF;
        
        -- Verifica se todos os dígitos são iguais (CPFs inválidos comuns)
        IF v_cpf = '00000000000' OR v_cpf = '11111111111' OR 
           v_cpf = '22222222222' OR v_cpf = '33333333333' OR 
           v_cpf = '44444444444' OR v_cpf = '55555555555' OR 
           v_cpf = '66666666666' OR v_cpf = '77777777777' OR 
           v_cpf = '88888888888' OR v_cpf = '99999999999' THEN
            RETURN FALSE;
        END IF;
        
        -- Valida primeiro dígito verificador
        v_soma := 0;
        FOR i IN 1..9 LOOP
            v_soma := v_soma + TO_NUMBER(SUBSTR(v_cpf, i, 1)) * (11 - i);
        END LOOP;
        
        v_digito := 11 - MOD(v_soma, 11);
        IF v_digito > 9 THEN
            v_digito := 0;
        END IF;
        
        IF v_digito != TO_NUMBER(SUBSTR(v_cpf, 10, 1)) THEN
            RETURN FALSE;
        END IF;
        
        -- Valida segundo dígito verificador
        v_soma := 0;
        FOR i IN 1..10 LOOP
            v_soma := v_soma + TO_NUMBER(SUBSTR(v_cpf, i, 1)) * (12 - i);
        END LOOP;
        
        v_digito := 11 - MOD(v_soma, 11);
        IF v_digito > 9 THEN
            v_digito := 0;
        END IF;
        
        IF v_digito != TO_NUMBER(SUBSTR(v_cpf, 11, 1)) THEN
            RETURN FALSE;
        END IF;
        
        RETURN TRUE;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN FALSE;
    END validar_cpf;
    
    -- ============================================
    -- FUNCTION: Validar Email
    -- ============================================
    FUNCTION validar_email(p_email IN VARCHAR2) RETURN BOOLEAN IS
    BEGIN
        -- Expressão regular básica para validação de email
        IF REGEXP_LIKE(p_email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$') THEN
            RETURN TRUE;
        ELSE
            RETURN FALSE;
        END IF;
    END validar_email;
    
    -- ============================================
    -- FUNCTION: Formatar Status
    -- ============================================
    FUNCTION formatar_status(p_status IN VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN INITCAP(LOWER(p_status));
    END formatar_status;
    
    -- ============================================
    -- FUNCTION: Obter Descrição do Status
    -- ============================================
    FUNCTION obter_descricao_status(p_status IN VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        CASE p_status
            WHEN 'ATIVO' THEN RETURN 'Empréstimo ativo';
            WHEN 'DEVOLVIDO' THEN RETURN 'Livro devolvido';
            WHEN 'ATRASADO' THEN RETURN 'Empréstimo atrasado';
            ELSE RETURN 'Status desconhecido';
        END CASE;
    END obter_descricao_status;
    
    -- ============================================
    -- FUNCTION: Obter Usuário do Banco
    -- ============================================
    FUNCTION obter_usuario_banco RETURN VARCHAR2 IS
    BEGIN
        RETURN USER;
    END obter_usuario_banco;
    
    -- ============================================
    -- FUNCTION: Obter Data do Servidor
    -- ============================================
    FUNCTION obter_data_servidor RETURN DATE IS
    BEGIN
        RETURN SYSDATE;
    END obter_data_servidor;
    
    -- ============================================
    -- PROCEDURE: Verificar Integridade dos Dados
    -- ============================================
    PROCEDURE verificar_integridade_dados IS
        v_livros_inconsistentes NUMBER;
        v_emprestimos_inconsistentes NUMBER;
    BEGIN
        DBMS_OUTPUT.PUT_LINE('=== VERIFICACAO DE INTEGRIDADE ===');
        
        -- Verificar livros com quantidade disponível negativa
        SELECT COUNT(*) INTO v_livros_inconsistentes
        FROM livros
        WHERE quantidade_disponivel < 0;
        
        IF v_livros_inconsistentes > 0 THEN
            DBMS_OUTPUT.PUT_LINE('ALERTA: ' || v_livros_inconsistentes || 
                                 ' livros com quantidade disponivel negativa!');
        ELSE
            DBMS_OUTPUT.PUT_LINE('OK: Livros com quantidade valida.');
        END IF;
        
        -- Verificar livros com quantidade disponível maior que total
        SELECT COUNT(*) INTO v_livros_inconsistentes
        FROM livros
        WHERE quantidade_disponivel > quantidade_total;
        
        IF v_livros_inconsistentes > 0 THEN
            DBMS_OUTPUT.PUT_LINE('ALERTA: ' || v_livros_inconsistentes || 
                                 ' livros com quantidade disponivel maior que total!');
        ELSE
            DBMS_OUTPUT.PUT_LINE('OK: Livros com disponibilidade coerente.');
        END IF;
        
        -- Verificar empréstimos com devolução antes do empréstimo
        SELECT COUNT(*) INTO v_emprestimos_inconsistentes
        FROM emprestimos
        WHERE data_devolucao_real IS NOT NULL 
          AND data_devolucao_real < data_emprestimo;
        
        IF v_emprestimos_inconsistentes > 0 THEN
            DBMS_OUTPUT.PUT_LINE('ALERTA: ' || v_emprestimos_inconsistentes || 
                                 ' emprestimos com data de devolucao invalida!');
        ELSE
            DBMS_OUTPUT.PUT_LINE('OK: Datas de devolucao validas.');
        END IF;
        
        DBMS_OUTPUT.PUT_LINE('=== FIM DA VERIFICACAO ===');
    END verificar_integridade_dados;

END pkg_utilidades;
/

/*
-- Testes das funções utilitárias
SET SERVEROUTPUT ON

-- Teste validar CPF
BEGIN
    IF pkg_utilidades.validar_cpf('123.456.789-00') THEN
        DBMS_OUTPUT.PUT_LINE('CPF valido');
    ELSE
        DBMS_OUTPUT.PUT_LINE('CPF invalido');
    END IF;
END;
/

-- Teste validar email
BEGIN
    IF pkg_utilidades.validar_email('teste@email.com') THEN
        DBMS_OUTPUT.PUT_LINE('Email valido');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Email invalido');
    END IF;
END;
/

-- Teste remover acentos
SELECT pkg_utilidades.remover_acentos('José da Silva') FROM DUAL;

-- Teste dias úteis
SELECT pkg_utilidades.dias_uteis(SYSDATE, SYSDATE+10) FROM DUAL;

-- Verificar integridade
EXEC pkg_utilidades.verificar_integridade_dados;
*/

