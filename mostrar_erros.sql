SET LINESIZE 200
SET PAGESIZE 100

PROMPT ========================================
PROMPT Erros de Compilação nos Objetos
PROMPT ========================================

SELECT name, type, line, text
FROM user_errors
WHERE name IN ('PKG_AUTENTICACAO', 'PKG_AUTORIZACAO', 'PKG_USUARIOS', 'PKG_AUTORES', 'PKG_LIVROS', 'PKG_EMPRESTIMOS', 'PKG_UTILIDADES',
               'TRG_AUDITORIA_AUTORES_INSERT', 'TRG_AUDITORIA_AUTORES_UPDATE', 
               'TRG_AUDITORIA_AUTORES_DELETE', 'TRG_AUDITORIA_LIVROS',
               'TRG_AUDITORIA_EMPRESTIMOS')
ORDER BY name, line;

EXIT
