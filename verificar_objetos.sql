SET LINESIZE 200
SET PAGESIZE 100
COLUMN object_name FORMAT A30
COLUMN object_type FORMAT A20
COLUMN status FORMAT A10

PROMPT ========================================
PROMPT Objetos PLSQL Compilados no Banco
PROMPT ========================================

SELECT object_name, object_type, status 
FROM user_objects 
WHERE object_type IN ('PACKAGE', 'PACKAGE BODY', 'FUNCTION', 'PROCEDURE', 'TRIGGER')
ORDER BY object_type, object_name;

PROMPT ========================================
PROMPT Tabelas do Banco de Dados
PROMPT ========================================

SELECT table_name FROM user_tables ORDER BY table_name;

EXIT

