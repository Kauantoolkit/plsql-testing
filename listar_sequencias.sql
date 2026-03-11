SET LINESIZE 200
PROMPT ========================================
PROMPT Sequências Existentes no Banco
PROMPT ========================================

SELECT sequence_name FROM user_sequences ORDER BY sequence_name;

EXIT

