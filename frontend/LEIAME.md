# Frontend - Sistema de Biblioteca

## Como Executar

### Passo 1: Instalar dependências

```powershell
cd frontend
npm install
```

### Passo 2: Iniciar o servidor

```powershell
# Desenvolvimento (com auto-reload)
npm run dev

# Produção
npm start
```

**Porta:** http://localhost:3000

### Passo 3: Acessar no navegador

Abra o navegador e acesso: **http://localhost:3000**

## Pré-requisitos

- Node.js instalado (versão 14+)
- Banco de dados Oracle rodando
- Scripts do banco de dados executados (via executar_tudo.ps1)

## Configuração

Se precisar alterar a conexão com o banco, edite o arquivo `server.js`:

```javascript
const dbConfig = {
  user: 'system',
  password: 'root',
  connectString: 'localhost:1521/xe'
};
```

## Funcionalidades

- Dashboard com estatísticas
- Listagem de Autores, Livros, Usuários
- Realizar novos empréstimos
- Registrar devoluções
- Visualizar empréstimos ativos e histórico

## API Endpoints

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| GET | /api/autores | Lista todos os autores |
| GET | /api/livros | Lista todos os livros |
| GET | /api/livros/disponiveis | Lista livros disponíveis |
| GET | /api/usuarios | Lista todos os usuários |
| GET | /api/emprestimos | Lista todos os empréstimos |
| GET | /api/emprestimos/ativos | Lista empréstimos ativos |
| GET | /api/dashboard | Estatísticas do sistema |
| POST | /api/emprestimos | Realiza novo empréstimo |
| POST | /api/emprestimos/devolucao | Registra devolução |

