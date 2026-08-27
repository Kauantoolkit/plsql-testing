-- Diagnóstico final autenticação
SET SERVEROUTPUT ON

PROMPT === USUARIOS ===
SELECT id_usuario, nome, email, id_perfil FROM usuarios WHERE id_usuario <=5 ORDER BY id_usuario;

PROMPT === PERFIS ===
SELECT * FROM perfis;

PROMPT === SENHAS ===
SELECT id_usuario FROM senhas_usuarios ORDER BY id_usuario;

PROMPT === ERROS COMPILACAO ===
SELECT name, line, text FROM user_errors WHERE name = 'PKG_AUTENTICACAO' ORDER BY line;

PROMPT === STATUS OBJETOS ===
SELECT object_name, object_type, status FROM user_objects WHERE object_name LIKE 'PKG_AUT%' ORDER BY 1;

PROMPT === Execute if users missing: @banco_dados/04_inserir_dados_teste.sql
/

