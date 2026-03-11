SET LINESIZE 200
PROMPT ========================================
PROMPT Estrutura da Tabela LOG_AUDITORIA
PROMPT ========================================

SELECT column_name, data_type, data_length
FROM user_tab_columns 
WHERE table_name = 'LOG_AUDITORIA'
ORDER BY column_id;

EXIT

