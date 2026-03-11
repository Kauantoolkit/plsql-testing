-- ============================================================================
-- Script: 01_criar_tabelas.sql
-- Descrição: Criação das tabelas do sistema de gestão de biblioteca
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- Tabela de Autores
CREATE TABLE autores (
    id_autor NUMBER(10) PRIMARY KEY,
    nome VARCHAR2(200) NOT NULL,
    nacionalidade VARCHAR2(100),
    data_nascimento DATE,
    biografia CLOB,
    data_cadastro DATE DEFAULT SYSDATE,
    ativo NUMBER(1) DEFAULT 1
);

-- Tabela de Usuarios
CREATE TABLE usuarios (
    id_usuario NUMBER(10) PRIMARY KEY,
    nome VARCHAR2(200) NOT NULL,
    cpf VARCHAR2(14) UNIQUE NOT NULL,
    email VARCHAR2(100),
    telefone VARCHAR2(20),
    endereco VARCHAR2(300),
    tipo_usuario VARCHAR2(20) DEFAULT 'ALUNO', -- ALUNO, PROFESSOR, FUNCIONARIO
    data_cadastro DATE DEFAULT SYSDATE,
    ativo NUMBER(1) DEFAULT 1,
    CONSTRAINT chk_tipo_usuario CHECK (tipo_usuario IN ('ALUNO', 'PROFESSOR', 'FUNCIONARIO'))
);

-- Tabela de Livros
CREATE TABLE livros (
    id_livro NUMBER(10) PRIMARY KEY,
    titulo VARCHAR2(300) NOT NULL,
    isbn VARCHAR2(20) UNIQUE,
    ano_publicacao NUMBER(4),
    edicao VARCHAR2(50),
    editora VARCHAR2(150),
    quantidade_total NUMBER(5) DEFAULT 1,
    quantidade_disponivel NUMBER(5) DEFAULT 1,
    localizacao VARCHAR2(100),
    categoria VARCHAR2(100),
    data_cadastro DATE DEFAULT SYSDATE,
    ativo NUMBER(1) DEFAULT 1
);

-- Tabela de Livros_Autores (relacionamento muitos-para-muitos)
CREATE TABLE livros_autores (
    id_livro NUMBER(10) NOT NULL,
    id_autor NUMBER(10) NOT NULL,
    PRIMARY KEY (id_livro, id_autor),
    FOREIGN KEY (id_livro) REFERENCES livros(id_livro) ON DELETE CASCADE,
    FOREIGN KEY (id_autor) REFERENCES autores(id_autor) ON DELETE CASCADE
);

-- Tabela de Emprestimos
CREATE TABLE emprestimos (
    id_emprestimo NUMBER(10) PRIMARY KEY,
    id_usuario NUMBER(10) NOT NULL,
    id_livro NUMBER(10) NOT NULL,
    data_emprestimo DATE DEFAULT SYSDATE,
    data_devolucao_prevista DATE NOT NULL,
    data_devolucao_real DATE,
    status VARCHAR2(20) DEFAULT 'ATIVO', -- ATIVO, DEVOLVIDO, ATRASADO
    observacoes VARCHAR2(500),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_livro) REFERENCES livros(id_livro),
    CONSTRAINT chk_status CHECK (status IN ('ATIVO', 'DEVOLVIDO', 'ATRASHADO'))
);

-- Tabela de Log de Auditoria
CREATE TABLE log_auditoria (
    id_log NUMBER(10) PRIMARY KEY,
    tabela_afetada VARCHAR2(50) NOT NULL,
    operacao VARCHAR2(10) NOT NULL, -- INSERT, UPDATE, DELETE
    usuario VARCHAR2(100) NOT NULL,
    data_operacao DATE DEFAULT SYSDATE,
    dados_antigos CLOB,
    dadosNovos CLOB,
    ip_origem VARCHAR2(50)
);

COMMENT ON TABLE autores IS 'Tabela de autores de livros';
COMMENT ON TABLE usuarios IS 'Tabela de usuarios da biblioteca';
COMMENT ON TABLE livros IS 'Tabela de livros';
COMMENT ON TABLE emprestimos IS 'Tabela de emprestimos de livros';
COMMENT ON TABLE log_auditoria IS 'Tabela de auditoria de operacoes';

-- Criar índices para melhor performance
CREATE INDEX idx_autores_nome ON autores(nome);
CREATE INDEX idx_livros_titulo ON livros(titulo);
CREATE INDEX idx_livros_isbn ON livros(isbn);
CREATE INDEX idx_emprestimos_usuario ON emprestimos(id_usuario);
CREATE INDEX idx_emprestimos_livro ON emprestimos(id_livro);
CREATE INDEX idx_emprestimos_status ON emprestimos(status);
CREATE INDEX idx_auditoria_data ON log_auditoria(data_operacao);

/

