-- ============================================================================
-- Script: 08_inserir_perfis_senhas_teste.sql
-- Versao FINAL: Perfis + senhas DINAMICAS via pkg_autenticacao
-- Fix: Syntax PRINT corrigido
-- ============================================================================

-- 1. CRIAR PERFIS RBAC (idempotente)
BEGIN
  DELETE perfis WHERE nome IN ('ADMIN','BIBLIOTECARIO','USUARIO');
END;
/

INSERT INTO perfis (id_perfil, nome, descricao, permissoes) VALUES (
    seq_perfis.NEXTVAL, 'ADMIN', 'Administrador completo', 
    '{"livros":"CRUD","usuarios":"CRUD","emprestimos":"CRUD","relatorios":"ALL"}'
);

INSERT INTO perfis (id_perfil, nome, descricao, permissoes) VALUES (
    seq_perfis.NEXTVAL, 'BIBLIOTECARIO', 'Gerencia biblioteca', 
    '{"livros":"CRUD","usuarios":"READ","emprestimos":"CRUD","relatorios":"BIBLIOTECA"}'
);

INSERT INTO perfis (id_perfil, nome, descricao, permissoes) VALUES (
    seq_perfis.NEXTVAL, 'USUARIO', 'Usuario comum', 
    '{"livros":"READ","usuarios":"SELF","emprestimos":"CRUD","relatorios":"PESSOAL"}'
);

-- 2. ASSOCIAR PERFIS usuarios existentes
UPDATE usuarios SET id_perfil = 1 WHERE id_usuario = 1;
UPDATE usuarios SET id_perfil = 2 WHERE id_usuario IN (2,4);
UPDATE usuarios SET id_perfil = 3 WHERE id_usuario IN (3,5);

COMMIT;

-- 3. RESET SENHAS DINAMICO (senha: 123456 para todos)
BEGIN
  pkg_autenticacao.reset_senha(1, '123456');
  pkg_autenticacao.reset_senha(2, '123456'); 
  pkg_autenticacao.reset_senha(3, '123456');
  pkg_autenticacao.reset_senha(4, '123456');
  pkg_autenticacao.reset_senha(5, '123456');
  COMMIT;
END;
/

-- 4. NOTIFICACOES TESTE
INSERT INTO notificacoes (id_notificacao, id_usuario, titulo, mensagem, tipo_notificacao, lida) VALUES
(seq_notificacoes.NEXTVAL, 1, 'Bem-vindo Admin!', 'Sistema refatorado com auth segura', 'INFO', 0),
(seq_notificacoes.NEXTVAL, 2, 'Nova feature', 'Gerencie reservas', 'AVISO', 0),
(seq_notificacoes.NEXTVAL, 3, 'Livro disponivel!', 'Sua reserva foi liberada', 'URGENTE', 0);

COMMIT;

PROMPT Perfis OK! Senha padrao: 123456 (IDs 1-5);
PROMPT Teste login: joao.silva@email.com / 123456;

