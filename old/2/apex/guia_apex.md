# Guia de Uso - APEX para Sistema de Biblioteca

## Visão Geral
Este guia explica como usar o Oracle APEX para criar a interface web do sistema de gestão de biblioteca.

## Pré-requisitos
- Oracle Database XE (21c ou 18c) instalado
- APEX habilitado no banco de dados

## Acessando o APEX

### URL de Acesso
```
http://localhost:8080/apex
```

### Credenciais Padrão (primeiro acesso)
- **Workspace**: INTERNAL
- **Usuário**: ADMIN
- **Senha**: A senha definida durante a instalação do Oracle

---

## Passo 1: Executar o Script de Preparação

Execute o script `instalar_apex.sql` que cria:
- Views para dashboards e listagens
- Procedures para operações (empréstimo/devolução)
- Functions para buscas

```powershell
.\executar_tudo.ps1
```

---

## Passo 2: Criar Aplicação no APEX

### 2.1 Acesse o APEX Application Builder

1. Faça login no APEX
2. Vá em **SQL Workshop** > **Utilities** > **Sample Datasets** (opcional)
3. Clique em **App Builder** > **Create**

### 2.2 Criar Nova Aplicação

1. Clique em **New Application**
2. Preencha:
   - **Name**: Biblioteca
   - **Schema**: SYSTEM
3. Clique em **Create Application**

### 2.3 Adicionar Páginas

Adicione as seguintes páginas:

#### Página 1: Dashboard
- **Type**: Blank
- **Name**: Dashboard
- **Interactive Grid** ou **Report** usando a view `VW_DASHBOARD`

#### Página 2: Autores
- **Type**: Interactive Grid
- **Table Name**: AUTORES
- **Allowed Operations**: Select, Insert, Update, Delete

#### Página 3: Livros
- **Type**: Interactive Grid
- **Table Name**: LIVROS
- **Allowed Operations**: Select, Insert, Update, Delete

#### Página 4: Usuários
- **Type**: Interactive Grid
- **Table Name**: USUARIOS
- **Allowed Operations**: Select, Insert, Update, Delete

#### Página 5: Empréstimos
- **Type**: Interactive Grid
- **Table Name**: EMPRESTIMOS
- **Allowed Operations**: Select, Insert, Update, Delete

#### Página 6: Realizar Empréstimo (Form)
- **Type**: Form
- **Table Name**: EMPRESTIMOS
- **Process**: Chamar procedure `SP_REALIZAR_EMPRESTIMO`

#### Página 7: Devolução (Form)
- **Type**: Form
- **Process**: Chamar procedure `SP_REALIZAR_DEVOLUCAO`

---

## Passo 3: Criar Regións e Itens

### Dashboard - Cards
```sql
-- Card: Total de Livros
SELECT COUNT(*) as total FROM livros WHERE ativo = 1

-- Card: Total de Autores
SELECT COUNT(*) as total FROM autores WHERE ativo = 1

-- Card: Usuários
SELECT COUNT(*) as total FROM usuarios WHERE ativo = 1

-- Card: Empréstimos Ativos
SELECT COUNT(*) as total FROM emprestimos WHERE status = 'ATIVO'
```

### Página de Empréstimo - Form
Crie um form com:
- **P5_ID_USUARIO**: Select List (LOV: `SELECT nome, id_usuario FROM usuarios`)
- **P5_ID_LIVRO**: Select List (LOV: `SELECT titulo || ' (' || quantidade_disponivel || ' disponíveis)', id_livro FROM livros WHERE quantidade_disponivel > 0`)
- **P5_DIAS**: Number Input (padrão: 7)

### Processo PL/SQL para Empréstimo
```plsql
DECLARE
    v_resultado VARCHAR2(200);
    v_id_emprestimo NUMBER;
BEGIN
    SP_REALIZAR_EMPRESTIMO(
        p_id_usuario => :P5_ID_USUARIO,
        p_id_livro => :P5_ID_LIVRO,
        p_dias_emprestimo => :P5_DIAS,
        p_resultado => v_resultado,
        p_id_emprestimo => v_id_emprestimo
    );
    
    APEX_MESSAGE.SHOW_NOTIFICATION(
        p_message => v_resultado,
        p_display_location => 'STATIC_INLINE'
    );
END;
```

---

## Estrutura de Arquivos APEX

```
apex/
├── aplicar.sql         # Script principal de aplicação (template)
├── instalar_apex.sql   # Views e Procedures para APEX
└── guia_apex.md        # Este arquivo
```

---

## Views Disponíveis

| View | Descrição |
|------|-----------|
| VW_DASHBOARD | Estatísticas gerais do sistema |
| VW_LISTA_AUTORES | Lista de autores ativos |
| VW_LIVROS_DISPONIVEIS | Livros com quantidade disponível |
| VW_EMPRESTIMOS_ATIVOS | Empréstimos ativos com dados de usuário/livro |
| VW_HISTORICO_EMPRESTIMOS | Histórico completo de empréstimos |

---

## Procedures/Functions Disponíveis

| Procedure | Função |
|-----------|--------|
| SP_REALIZAR_EMPRESTIMO | Realiza um novo empréstimo |
| SP_REALIZAR_DEVOLUCAO | Registra devolução de livro |
| FN_BUSCAR_LIVROS | Busca livros por termo (retorna lista) |

---

## Executando a Aplicação

1. No APEX, vá em **App Builder**
2. Selecione a aplicação **Biblioteca**
3. Clique em **Run**
4. A aplicação abrirá em uma nova aba do navegador

---

## Solução de Problemas

### APEX não está instalado
```bash
-- Execute como SYSDBA
@$ORACLE_HOME/apex/apexins.sql SYSAUX SYSAUX TEMP /i/
```

### Não consegue acessar o APEX
- Verifique se o Listener do Oracle está rodando
- Verifique a porta 8080 não está em uso

### Erro ao criar procedimentos
- Verifique se o usuário tem privilégios EXECUTE
- Compile os objetos PLSQL primeiro

---

## Próximos Passos

1. Customize o tema da aplicação
2. Adicione validações
3. Configure autenticação
4. Deploy em produção

