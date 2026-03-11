# Sistema de Gestão de Biblioteca - Documentação

## Visão Geral
Este projeto foi desenvolvido para fins de estudo, demonstrando a integração entre PLSQL e Oracle Forms para criar um sistema completo de gestão de biblioteca.

## Estrutura do Projeto

```
plsql/
├── PLANO_PROJETO.md              # Plano detalhado do projeto
├── banco_dados/                  # Scripts do banco de dados
│   ├── 01_criar_tabelas.sql     # Criação das tabelas
│   ├── 02_sequencias.sql         # Sequences
│   ├── 03_constraints.sql       # Constraints e chaves
│   └── 04_inserir_dados_teste.sql # Dados para teste
├── plsql_objects/                # Objetos PLSQL
│   ├── pacote_autores.sql       # Package de Autores
│   ├── pacote_livros.sql        # Package de Livros
│   ├── pacote_emprestimos.sql   # Package de Empréstimos
│   ├── funcoes_utilitarias.sql  # Funções Utilitárias
│   └── triggers_auditoria.sql    # Triggers de Auditoria
├── oracle_forms/                  # Documentação dos Forms
│   ├── form_autores.md          # Formulário de Autores
│   ├── form_livros.md           # Formulário de Livros
│   ├── form_emprestimos.md      # Formulário de Empréstimos
│   └── form_principal.md        # Formulário Principal/Menu
└── documentacao/                 # Documentação adicional
    ├── LEIAME.md                 # Este arquivo
    └── guia_estudo.md            # Guia de estudo
```

## Requisitos do Sistema

### Software Necessário
- Oracle Database 11g ou superior
- Oracle Forms 6i ou superior
- SQL*Plus ou SQL Developer (para executar scripts)
- Browser compatível com Oracle Forms (para Oracle Forms 12c+)

### Configuração Recomendada
- Memória: Mínimo 4GB RAM
- Espaço em disco: 10GB livres
- Sistema operacional: Windows Server / Windows 10

---

## O que é necessário para rodar

### 1. Software Obrigatório

| Software | Versão | Onde Baixar |
|----------|--------|-------------|
| **Oracle Database XE** | 21c ou 18c | oracle.com (gratuito) |
| **SQL Developer** | Qualquer versão | oracle.com (gratuito) |
| **Oracle Forms Builder** | 6i ou superior | Parte do Oracle Developer Suite (licenciado) |

### 2. Como Executar os Scripts

**Passo 1:** Conecte ao banco
```bash
sqlplus usuario/senha@localhost:1521/xepdb1
```

**Passo 2:** Execute os scripts na ordem
```sql
@banco_dados/01_criar_tabelas.sql
@banco_dados/02_sequencias.sql
@banco_dados/03_constraints.sql
@banco_dados/04_inserir_dados_teste.sql
```

**Passo 3:** Compile os packages
```sql
@plsql_objects/pacote_autores.sql
@plsql_objects/pacote_livros.sql
@plsql_objects/pacote_emprestimos.sql
@plsql_objects/funcoes_utilitarias.sql
@plsql_objects/triggers_auditoria.sql
```

### 3. Para os Formulários Oracle Forms

- Abra o **Oracle Forms Builder**
- Crie os formulários seguindo a especificação em `oracle_forms/`
- Compile e faça o deploy no servidor de aplicações

### Nota Importante
Oracle Forms é um software proprietário que requer licença comercial. Se você não tem acesso, pode estudar apenas o código PLSQL usando o SQL Developer (gratuito).

## Instalação

### Passo 1: Criar o Usuário do Banco de Dados
```sql
CREATE USER biblioteca IDENTIFIED BY senha_biblioteca
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP;

GRANT CONNECT, RESOURCE TO biblioteca;
GRANT UNLIMITED QUOTA TO biblioteca;
```

### Passo 2: Executar Scripts do Banco de Dados
Execute os scripts na seguinte ordem:

1. `01_criar_tabelas.sql` - Cria as tabelas
2. `02_sequencias.sql` - Cria as sequências
3. `03_constraints.sql` - Adiciona constraints
4. `04_inserir_dados_teste.sql` - Insere dados de teste

### Passo 3: Compilar Objetos PLSQL
Execute os scripts na pasta `plsql_objects/`:

1. `pacote_autores.sql`
2. `pacote_livros.sql`
3. `pacote_emprestimos.sql`
4. `funcoes_utilitarias.sql`
5. `triggers_auditoria.sql`

### Passo 4: Configurar Oracle Forms
1. Compile os formulários usando Oracle Forms Builder
2. Configure o repositório de objetos
3. Deploy no servidor de aplicações

## Funcionalidades

### Módulo de Autores
- Cadastro de autores
- Busca por nome
- Listagem de autores ativos
- Associação de autores a livros

### Módulo de Livros
- Cadastro de livros
- Busca por título, ISBN, categoria
- Controle de quantidade
- Localização física

### Módulo de Empréstimos
- Registro de empréstimos
- Controle de devolução
- Renovação de prazos
- Cálculo de multas

### Módulo de Relatórios
- Livros por categoria
- Empréstimos por período
- Usuários inadimplentes
- Livros mais emprestados

## Tabelas do Sistema

### AUTORES
Armazena informações dos autores dos livros.

### USUARIOS
Armazena informações dos usuários da biblioteca.

### LIVROS
Armazena informações dos livros disponíveis.

### LIVROS_AUTORES
Relacionamento muitos-para-muitos entre livros e autores.

### EMPRESTIMOS
Registra os empréstimos de livros aos usuários.

### LOG_AUDITORIA
Registra todas as operações realizadas no sistema.

## Packages PLSQL

### PKG_AUTORES
Responsável por todas as operações CRUD relacionadas a autores.

### PKG_LIVROS
Gerencia operações com livros, incluindo controle de disponibilidade.

### PKG_EMPRESTIMOS
Controla o ciclo de vida dos empréstimos, incluindo multas.

### PKG_UTILIDADES
Funções e procedures utilitárias para todo o sistema.

## Triggers de Auditoria

O sistema possui triggers que registram automaticamente:
- Inserções
- Atualizações
- Exclusões

Todas as operações são armazenadas na tabela LOG_AUDITORIA.

## Controles de Negocio

### Regras de Empréstimo
- **Aluno**: 7 dias, máximo 3 livros
- **Professor**: 14 dias, máximo 5 livros
- **Funcionário**: 7 dias, máximo 3 livros

### Multas
- R$ 1,00 por dia de atraso
- Suspensão de empréstimo com multas pendentes

## Suporte

Para dúvidas sobre o projeto, consulte:
- `guia_estudo.md` - Guia de estudo recomendado
- Código fonte dos packages - Comentários detalhados

## Licença

Este projeto é de uso educacional, livre para estudo e modificação.

---

Autor: Kauan
Data: 2024
Versão: 1.0

