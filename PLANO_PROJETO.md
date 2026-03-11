# Plano do Projeto: Sistema de Gestão de Biblioteca em PLSQL/Oracle Forms

## 1. Visão Geral do Projeto
Criar um sistema completo de gestão de biblioteca para estudo de PLSQL e Oracle Forms, contendo:
- Estrutura de banco de dados (tabelas, sequences, constraints)
- Objetos PLSQL (packages, procedures, functions, triggers)
- Exemplos de Oracle Forms (documentação e scripts)

## 2. Estrutura de Arquivos a Criar

### 2.1 Diretório: /banco_dados/
- `01_criar_tabelas.sql` - Criação das tabelas
- `02_sequencias.sql` - Sequences para PKs
- `03_constraints.sql` - Chaves estrangeiras e constraints
- `04_inserir_dados_teste.sql` - Dados para teste

### 2.2 Diretório: /plsql_objects/
- `pacote_autores.sql` - Package para operações com autores
- `pacote_livros.sql` - Package para operações com livros
- `pacote_emprestimos.sql` - Package para operações com empréstimos
- `funcoes_utilitarias.sql` - Funções de uso geral
- `triggers_auditoria.sql` - Triggers para auditoria

### 2.3 Diretório: /oracle_forms/
- `form_autores.md` - Especificação do Form de Autores
- `form_livros.md` - Especificação do Form de Livros
- `form_emprestimos.md` - Especificação do Form de Empréstimos
- `form_principal.md` - Form Principal/Menu

### 2.4 Diretório: /documentacao/
- `LEIAME.md` - Documentação principal
- `guia_estudo.md` - Guia de estudo recomendado

## 3. Modelo de Dados

### Tabelas Principais:
1. **AUTORES** - Armazena informações dos autores
2. **LIVROS** - Armazena informações dos livros
3. **EMPRESTIMOS** - Registra empréstimos de livros
4. **USUARIOS** - Usuários da biblioteca
5. **LOG_AUDITORIA** - Auditoria de operações

## 4. Funcionalidades a Implementar

### Package AUTORES:
- Inserir autor
- Atualizar autor
- Excluir autor
- Listar todos autores
- Buscar autor por ID
- Buscar autor por nome

### Package LIVROS:
- Inserir livro
- Atualizar livro
- Excluir livro
- Listar livros disponíveis
- Buscar livro por título
- Atualizar status de disponibilidade

### Package EMPRESTIMOS:
- Registrar empréstimo
- Registrar devolução
- Listar empréstimos ativos
- Listar histórico de empréstimos
- Calcular multa por atraso

## 5. Oracle Forms

### Formulários a serem documentados:
1. **Form Autores** - CRUD completo de autores
2. **Form Livros** - CRUD completo de livros com busca
3. **Form Empréstimos** - Registro e devolução de empréstimos
4. **Form Principal** - Menu de navegação

## 6. Dependências
- Oracle Database 11g ou superior
- Oracle Forms 6i ou superior (para os forms)
- SQL*Plus ou SQL Developer (para executar scripts)

## 7. Ordem de Execução
1. Executar scripts em /banco_dados/ na ordem numérica
2. Compilar objetos em /plsql_objects/
3. Consultar documentação em /documentacao/
4. Estudar forms em /oracle_forms/

