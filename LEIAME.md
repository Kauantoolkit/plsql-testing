# Sistema de Gestão de Biblioteca - Guia Rápido

## Como Executar o Projeto

### Passo 1: Execute o Script do Banco de Dados
```powershell
.\executar_tudo.ps1
```

Este script vai:
- Criar as tabelas do banco de dados
- Criar as sequences
- Criar as constraints
- Inserir dados de teste
- Compilar os packages PLSQL

### Passo 2: Inicie o Frontend

```powershell
cd frontend
npm install
npm start
```

### Passo 3: Acesse no Navegador

Abra o navegador e vá para: **http://localhost:3000**

---

## Funcionalidades do Sistema

- **Dashboard**: Estatísticas gerais do sistema
- **Autores**: Lista e gerenciamento de autores
- **Livros**: Lista e gerenciamento de livros
- **Usuários**: Lista e gerenciamento de usuários
- **Empréstimos**: Visualizar e gerenciar empréstimos
- **Novo Empréstimo**: Realizar novos empréstimos
- **Devolução**: Registrar devoluções de livros

---

## Arquivos do Projeto

```
plsql/
├── executar_tudo.ps1      # Script principal do banco
├── banco_dados/          # Scripts de criação do banco
│   ├── 01_criar_tabelas.sql
│   ├── 02_sequencias.sql
│   ├── 03_constraints.sql
│   └── 04_inserir_dados_teste.sql
├── plsql_objects/         # Packages PLSQL
│   ├── pacote_autores.sql
│   ├── pacote_livros.sql
│   ├── pacote_emprestimos.sql
│   └── triggers_auditoria.sql
└── frontend/             # Interface web (Node.js + HTML)
    ├── package.json
    ├── server.js
    └── public/
        └── index.html
```

---

## Precisa de Ajuda?

Se o banco Oracle não está rodando:
1. Inicie o "Oracle Database Service XE" nos serviços do Windows
2. Ou pelo prompt: `lsnrctl start`

Se o frontend não conectar no banco, verifique:
1. Se o banco Oracle está rodando
2. Se as credenciais em `frontend/server.js` estão corretas
3. Se o pacote `oracledb` foi instalado corretamente

---

## Alternativa: Usar SQL Developer

Se preferir usar o SQL Developer:

1. Abra o **SQL Developer**
2. Conecte-se ao banco:
   - Nome: SYSTEM
   - Usuário: system
   - Senha: root
   - Host: localhost
   - Porta: 1521
   - SID: xe

