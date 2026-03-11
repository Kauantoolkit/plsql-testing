-- ============================================================================
-- Script: 04_inserir_dados_teste.sql
-- Descrição: Inserção de dados de teste para o sistema de biblioteca
-- Autor: Kauan
-- Data: 2024
-- ============================================================================

-- Inserir Autores de teste
INSERT INTO autores (id_autor, nome, nacionalidade, data_nascimento, biografia)
VALUES (seq_autores.NEXTVAL, 'José de Alencar', 'Brasileira', TO_DATE('1829-04-01', 'YYYY-MM-DD'), 
        'José de Alencar foi um advogado, jornalista,dramaturgo e romanceista brasileiro.');

INSERT INTO autores (id_autor, nome, nacionalidade, data_nascimento, biografia)
VALUES (seq_autores.NEXTVAL, 'Machado de Assis', 'Brasileira', TO_DATE('1839-06-21', 'YYYY-MM-DD'), 
        'Joaquim Maria Machado de Assis foi um escritor brasileiro, amplamente considerado o maior nome da literatura brasileira.');

INSERT INTO autores (id_autor, nome, nacionalidade, data_nascimento, biografia)
VALUES (seq_autores.NEXTVAL, 'Clarice Lispector', 'Brasileira', TO_DATE('1920-12-10', 'YYYY-MM-DD'), 
        'Clarice Lispector foi uma jornalista e писатель (escritora) brasileira.');

INSERT INTO autores (id_autor, nome, nacionalidade, data_nascimento, biografia)
VALUES (seq_autores.NEXTVAL, 'Carlos Drummond de Andrade', 'Brasileira', TO_DATE('1902-10-31', 'YYYY-MM-DD'), 
        'Carlos Drummond de Andrade foi um poeta, contista e cronista brasileiro.');

INSERT INTO autores (id_autor, nome, nacionalidade, data_nascimento, biografia)
VALUES (seq_autores.NEXTVAL, 'Gabriel García Márquez', 'Colombiana', TO_DATE('1927-03-06', 'YYYY-MM-DD'), 
        'Gabriel José de la Concordia García Márquez foi um escritor e jornalista colombiano.');

-- Inserir Usuarios de teste
INSERT INTO usuarios (id_usuario, nome, cpf, email, telefone, tipo_usuario)
VALUES (seq_usuarios.NEXTVAL, 'João Silva Santos', '123.456.789-00', 'joao.silva@email.com', '(11) 99999-0001', 'ALUNO');

INSERT INTO usuarios (id_usuario, nome, cpf, email, telefone, tipo_usuario)
VALUES (seq_usuarios.NEXTVAL, 'Maria Oliveira', '234.567.891-00', 'maria.oliveira@email.com', '(11) 99999-0002', 'PROFESSOR');

INSERT INTO usuarios (id_usuario, nome, cpf, email, telefone, tipo_usuario)
VALUES (seq_usuarios.NEXTVAL, 'Pedro Costa', '345.678.912-00', 'pedro.costa@email.com', '(11) 99999-0003', 'ALUNO');

INSERT INTO usuarios (id_usuario, nome, cpf, email, telefone, tipo_usuario)
VALUES (seq_usuarios.NEXTVAL, 'Ana Pereira', '456.789.123-00', 'ana.pereira@email.com', '(11) 99999-0004', 'FUNCIONARIO');

INSERT INTO usuarios (id_usuario, nome, cpf, email, telefone, tipo_usuario)
VALUES (seq_usuarios.NEXTVAL, 'Carlos Souza', '567.891.234-00', 'carlos.souza@email.com', '(11) 99999-0005', 'ALUNO');

-- Inserir Livros de teste
INSERT INTO livros (id_livro, titulo, isbn, ano_publicacao, edicao, editora, quantidade_total, quantidade_disponivel, localizacao, categoria)
VALUES (seq_livros.NEXTVAL, 'O Primo Basílio', '978-85-209-1234-5', 1878, '1ª', 'Companhia das Letras', 3, 3, 'A-01-01', 'Romance');

INSERT INTO livros (id_livro, titulo, isbn, ano_publicacao, edicao, editora, quantidade_total, quantidade_disponivel, localizacao, categoria)
VALUES (seq_livros.NEXTVAL, 'Dom Casmurro', '978-85-209-2345-6', 1899, '1ª', 'Companhia das Letras', 5, 4, 'A-01-02', 'Romance');

INSERT INTO livros (id_livro, titulo, isbn, ano_publicacao, edicao, editora, quantidade_total, quantidade_disponivel, localizacao, categoria)
VALUES (seq_livros.NEXTVAL, 'A Hora da Estrela', '978-85-209-3456-7', 1977, '1ª', 'Record', 2, 2, 'A-02-01', 'Romance');

INSERT INTO livros (id_livro, titulo, isbn, ano_publicacao, edicao, editora, quantidade_total, quantidade_disponivel, localizacao, categoria)
VALUES (seq_livros.NEXTVAL, '100 Melhores Poemas', '978-85-209-4567-8', 2001, '1ª', 'Global', 2, 2, 'P-01-01', 'Poesia');

INSERT INTO livros (id_livro, titulo, isbn, ano_publicacao, edicao, editora, quantidade_total, quantidade_disponivel, localizacao, categoria)
VALUES (seq_livros.NEXTVAL, 'Cem Anos de Solidão', '978-85-209-5678-9', 1967, '1ª', 'Record', 4, 3, 'A-03-01', 'Romance');

INSERT INTO livros (id_livro, titulo, isbn, ano_publicacao, edicao, editora, quantidade_total, quantidade_disponivel, localizacao, categoria)
VALUES (seq_livros.NEXTVAL, 'Iracema', '978-85-209-6789-0', 1857, '1ª', 'Companhia das Letras', 3, 3, 'A-04-01', 'Romance');

INSERT INTO livros (id_livro, titulo, isbn, ano_publicacao, edicao, editora, quantidade_total, quantidade_disponivel, localizacao, categoria)
VALUES (seq_livros.NEXTVAL, '出会いの達人', '978-85-209-7890-1', 2010, '1ª', 'Moderna', 2, 2, 'R-01-01', 'Referência');

-- Relacionar Livros com Autores (muitos-para-muitos)
-- O Primo Basílio - José de Alencar
INSERT INTO livros_autores (id_livro, id_autor) VALUES (1, 1);

-- Dom Casmurro - Machado de Assis
INSERT INTO livros_autores (id_livro, id_autor) VALUES (2, 2);

-- A Hora da Estrela - Clarice Lispector
INSERT INTO livros_autores (id_livro, id_autor) VALUES (3, 3);

-- 100 Melhores Poemas - Carlos Drummond de Andrade
INSERT INTO livros_autores (id_livro, id_autor) VALUES (4, 4);

-- Cem Anos de Solidão - Gabriel García Márquez
INSERT INTO livros_autores (id_livro, id_autor) VALUES (5, 5);

-- Iracema - José de Alencar
INSERT INTO livros_autores (id_livro, id_autor) VALUES (6, 1);

-- Inserir alguns empréstimos de teste
-- Empréstimo ativo
INSERT INTO emprestimos (id_emprestimo, id_usuario, id_livro, data_emprestimo, data_devolucao_prevista, status)
VALUES (seq_emprestimos.NEXTVAL, 1, 2, SYSDATE - 5, SYSDATE + 9, 'ATIVO');

-- Empréstimo ativo com livro 5
INSERT INTO emprestimos (id_emprestimo, id_usuario, id_livro, data_emprestimo, data_devolucao_prevista, status)
VALUES (seq_emprestimos.NEXTVAL, 3, 5, SYSDATE - 10, SYSDATE + 4, 'ATIVO');

-- Empréstimo atrasado
INSERT INTO emprestimos (id_emprestimo, id_usuario, id_livro, data_emprestimo, data_devolucao_prevista, status)
VALUES (seq_emprestimos.NEXTVAL, 5, 2, SYSDATE - 20, SYSDATE - 5, 'ATRASADO');

-- Atualizar quantidade disponível dos livros emprestados
UPDATE livros SET quantidade_disponivel = quantidade_disponivel - 1 WHERE id_livro = 2;
UPDATE livros SET quantidade_disponivel = quantidade_disponivel - 1 WHERE id_livro = 5;
UPDATE livros SET quantidade_disponivel = quantidade_disponivel - 1 WHERE id_livro = 2;

-- Confirmar transação
COMMIT;

/

