-- Cleanup seguro packages para plsql-only.ps1 -Clean
WHENEVER SQLERROR CONTINUE
DROP PACKAGE BODY pkg_autenticacao;
DROP PACKAGE pkg_autenticacao;
DROP PACKAGE BODY pkg_autorizacao;
DROP PACKAGE pkg_autorizacao;
DROP PACKAGE BODY pkg_usuarios;
DROP PACKAGE pkg_usuarios;
DROP PACKAGE BODY pkg_autores;
DROP PACKAGE pkg_autores;
DROP PACKAGE BODY pkg_livros;
DROP PACKAGE pkg_livros;
DROP PACKAGE BODY pkg_emprestimos;
DROP PACKAGE pkg_emprestimos;
PROMPT ✅ Packages limpos (ignorou inexistentes)

