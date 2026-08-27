-- =============================================================================
-- Script: 00_criar_schema_biblioteca.sql (PROTEGIDO vs SYS pollution)
-- Propósito: Criar schema BIBLIOTECA (FAIL-SAFE: APENAS SYSTEM)
-- Execute EXCLUSIVAMENTE como SYSTEM/root@xe
-- =============================================================================

-- 🚫 FAIL-SAFE: ABORRA se não SYSTEM
DECLARE
  v_user VARCHAR2(30);
BEGIN
  SELECT USER INTO v_user FROM DUAL;
  IF UPPER(v_user) != 'SYSTEM' THEN
    RAISE_APPLICATION_ERROR(-20001, '🚫 ERRO CRÍTICO: Execute APENAS como SYSTEM! Current: ''' || v_user || '''');
  END IF;
END;
/
PROMPT '✅ Running as SYSTEM ✓ - Schema protection active!'

PROMPT '=== Limpando schema anterior (se existir) ==='
BEGIN
   EXECUTE IMMEDIATE 'DROP USER biblioteca CASCADE';
EXCEPTION
   WHEN OTHERS THEN NULL; -- Ignora se não existir
END;
/

PROMPT '=== Criando usuário biblioteca/root ==='
CREATE USER biblioteca IDENTIFIED BY root
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON USERS;

PROMPT '=== Concedendo privilégios necessários ==='
GRANT CREATE SESSION TO biblioteca;
GRANT CREATE TABLE TO biblioteca;
GRANT CREATE SEQUENCE TO biblioteca;
GRANT CREATE PROCEDURE TO biblioteca;
GRANT CREATE TRIGGER TO biblioteca;
GRANT CREATE TYPE TO biblioteca;
GRANT CREATE VIEW TO biblioteca;
GRANT UNLIMITED TABLESPACE TO biblioteca;

-- Privilegios para pacotes DBMS_*
GRANT EXECUTE ON DBMS_CRYPTO TO biblioteca;
GRANT EXECUTE ON DBMS_RANDOM TO biblioteca;

PROMPT '=== Schema BIBLIOTECA criado com sucesso! ==='
PROMPT 'Proximo: conectar como biblioteca/root@xe para os demais scripts.'

-- Teste conexão (opcional)
-- CONNECT biblioteca/root@xe

PROMPT '=== Verificar: SELECT * FROM all_users WHERE username=''BIBLIOTECA''; ==='

