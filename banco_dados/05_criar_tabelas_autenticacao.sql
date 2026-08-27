-- ============================================================================
-- Script: 05_criar_tabelas_autenticacao.sql
-- Descrição: Tabelas para sistema completo de autenticação e autorização
-- Autor: BLACKBOXAI - Evolução Completa Sistema Biblioteca
-- Data: $(date)
-- ============================================================================

-- Tabela PERFIS (RBAC - Role Based Access Control)
CREATE TABLE perfis (
    id_perfil NUMBER(5) PRIMARY KEY,
    nome VARCHAR2(50) NOT NULL UNIQUE,
    descricao VARCHAR2(200),
    permissoes CLOB, -- JSON: {"livros":"CRUD", "usuarios":"READ"}
    ativo NUMBER(1) DEFAULT 1,
    data_criacao DATE DEFAULT SYSDATE
);
COMMENT ON TABLE perfis IS 'Perfis de acesso do sistema (ADMIN, BIBLIOTECARIO, USUARIO)';

-- Tabela SENHAS_USUARIOS (senhas hash + bloqueio)
CREATE TABLE senhas_usuarios (
    id_usuario NUMBER(10) NOT NULL,
    senha_hash VARCHAR2(255) NOT NULL,
    salt VARCHAR2(32) NOT NULL,
    tentativas_falhas NUMBER(3) DEFAULT 0,
    bloqueado_ate DATE,
    data_ultimo_acesso DATE,
    ultimo_ip VARCHAR2(45),
    PRIMARY KEY (id_usuario),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE CASCADE
);
COMMENT ON TABLE senhas_usuarios IS 'Senhas criptografadas + controle de bloqueio';

-- Tabela SESSOES (JWT + controle sessões ativas)
CREATE TABLE sessoes (
    id_sessao VARCHAR2(128) PRIMARY KEY,
    id_usuario NUMBER(10) NOT NULL,
    token_hash VARCHAR2(512) NOT NULL,
    refresh_token VARCHAR2(512),
    expiracao DATE NOT NULL,
    ip_origem VARCHAR2(45),
    user_agent VARCHAR2(500),
    ativo NUMBER(1) DEFAULT 1,
    data_criacao DATE DEFAULT SYSDATE,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
);
COMMENT ON TABLE sessoes IS 'Sessões ativas dos usuários (JWT tokens)';

-- Tabela RESERVAS (fila inteligente de reservas)
CREATE TABLE reservas (
    id_reserva NUMBER(10) PRIMARY KEY,
    id_usuario NUMBER(10) NOT NULL,
    id_livro NUMBER(10) NOT NULL,
    data_reserva DATE DEFAULT SYSDATE,
    status VARCHAR2(20) DEFAULT 'AGUARDANDO', -- AGUARDANDO, DISPONIVEL, FINALIZADA, CANCELADA
    prioridade NUMBER(3) DEFAULT 1,
    data_notificacao DATE,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_livro) REFERENCES livros(id_livro),
    CONSTRAINT chk_status_reserva CHECK (status IN ('AGUARDANDO','DISPONIVEL','FINALIZADA','CANCELADA'))
);
COMMENT ON TABLE reservas IS 'Sistema de reservas/fila de espera para livros';

-- Tabela NOTIFICACOES (push notifications internas)
CREATE TABLE notificacoes (
    id_notificacao NUMBER(10) PRIMARY KEY,
    id_usuario NUMBER(10),
    titulo VARCHAR2(200) NOT NULL,
    mensagem CLOB,
    tipo_notificacao VARCHAR2(20) DEFAULT 'INFO', -- INFO, AVISO, URGENTE, MULTA
    lida NUMBER(1) DEFAULT 0,
    data_criacao DATE DEFAULT SYSDATE,
    data_lida DATE,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
);
COMMENT ON TABLE notificacoes IS 'Notificações push internas do sistema';

-- ALTER TABLE usuarios ADD foto_perfil (avatar)
ALTER TABLE usuarios ADD (
    foto_perfil BLOB,
    id_perfil NUMBER(5),
    data_ultimo_login DATE
);
ALTER TABLE usuarios ADD CONSTRAINT fk_usuario_perfil 
    FOREIGN KEY (id_perfil) REFERENCES perfis(id_perfil);

-- Indexes para performance
CREATE INDEX idx_sessoes_usuario ON sessoes(id_usuario);
CREATE INDEX idx_sessoes_expiracao ON sessoes(expiracao);
CREATE INDEX idx_reservas_usuario ON reservas(id_usuario);
CREATE INDEX idx_reservas_livro ON reservas(id_livro);  
CREATE INDEX idx_reservas_status ON reservas(status);
CREATE INDEX idx_notificacoes_usuario ON notificacoes(id_usuario);
CREATE INDEX idx_notificacoes_lida ON notificacoes(lida);

-- Comments
COMMENT ON COLUMN usuarios.foto_perfil IS 'Foto de perfil do usuário (BLOB)';
COMMENT ON COLUMN usuarios.id_perfil IS 'Perfil de acesso (RBAC)';
COMMENT ON COLUMN usuarios.data_ultimo_login IS 'Último login bem-sucedido';

-- Limpar objetos inválidos
PURGE RECYCLEBIN;

PRINT '✅ Tabelas de autenticação criadas com sucesso!'
/

