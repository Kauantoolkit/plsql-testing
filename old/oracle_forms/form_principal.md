# Especificação do Formulário Principal (Menu)

## Visão Geral
Formulário principal do sistema de gestão de biblioteca que serve como ponto central de navegação para todas as funcionalidades.

## Características do Formulário

### Tipo de Formulário
- **MDI (Multiple Document Interface)**: Formulário container
- **Non-Data Block**: Sem bloco de dados associado

### Estrutura Visual
```
+------------------------------------------------------------------+
|  [Logo]  SISTEMA DE GESTÃO DE BIBLIOTECA           [Usuário]    |
+------------------------------------------------------------------+
|                                                                  |
|  +------------------------------------------------------------+  |
|  |                    MENU PRINCIPAL                          |  |
|  +------------------------------------------------------------+  |
|  |                                                            |  |
|  |  [ICONE]  CADASTROS                                 [>>] |  |
|  |            ├── Autores                                     |  |
|  |            ├── Livros                                       |  |
|  |            ├── Usuários                                    |  |
|  |                                                            |  |
|  |  [ICONE]  EMPRÉSTIMOS                                [>>] |  |
|  |            ├── Novo Empréstimo                             |  |
|  |            ├── Devolução                                   |  |
|  |            ├── Renovação                                   |  |
|  |            ├── Consulta                                    |  |
|  |                                                            |  |
|  |  [ICONE]  RELATÓRIOS                                  [>>] |  |
|  |            ├── Livros por Categoria                        |  |
|  |            ├── Empréstimos por Período                     |  |
|  |            ├── Usuários Inadimplentes                      |  |
|  |            ├── Livros Mais Emprestados                      |  |
|  |                                                            |  |
|  |  [ICONE]  UTILITÁRIOS                                 [>>] |  |
|  |            ├── Verificar Dados                             |  |
|  |            ├── Auditoria                                   |  |
|  |            ├── Sobre                                       |  |
|  |                                                            |  |
|  +------------------------------------------------------------+  |
|                                                                  |
+------------------------------------------------------------------+
|  Status: Pronto | Usuário: ADMIN | Data: __/__/____            |
+------------------------------------------------------------------+
```

## Código PLSQL do Formulário

### WHEN-NEW-FORM-INSTANCE
```plsql
-- Inicialização do formulário
DECLARE
BEGIN
    -- Configura ambiente
    :SYSTEM.MESSAGE_LEVEL := 25;
    
    -- Configura título com versão
    :SYSTEM.FORM_STATUS := 'LIBRARY MANAGEMENT v1.0';
    
    -- Inicializa timer para atualização automática
    CREATE_TIMER('TIMER_STATUS', 60, NO-REPEAT);
    
    -- Carrega informações do usuário logado
    :PARAMETER.USUARIO_LOGADO := GET_APP_PROPERTY(USERNAME);
    :PARAMETER.DATA_ACESSO := SYSDATE;
    
    -- Configura look and feel
    SET_APPLICATION_PROPERTY(CURSOR_STYLE, 'DEFAULT');
END;
```

### WHEN-TIMER-EXPIRED
```plsql
-- Atualiza status periodicamente
DECLARE
    v_timer_name VARCHAR2(30) := GET_TIMER_NAME;
BEGIN
    IF v_timer_name = 'TIMER_STATUS' THEN
        -- Atualiza contadores
        :PARAMETER.TOTAL_LIVROS := PKG_LIVROS.contar_livros_disponiveis;
        :PARAMETER.TOTAL_EMPRESTIMOS_ATIVOS := PKG_EMPRESTIMOS.total_emprestimos_ativos;
        :PARAMETER.TOTAL_ATRASADOS := PKG_EMPRESTIMOS.total_emprestimos_atrasados;
        
        -- Atualiza data/hora
        :PARAMETER.HORA_ATUAL := TO_CHAR(SYSDATE, 'HH24:MI:SS');
    END IF;
END;
```

## Procedures de Navegação

### p_chamar_form_autores
```plsql
PROCEDURE p_chamar_form_autores IS
BEGIN
    -- Abre formulário de autores
    CALL_FORM('FORM_AUTORES', NO_HIDE, DO_REPLACE);
END;
```

### p_chamar_form_livros
```plsql
PROCEDURE p_chamar_form_livros IS
BEGIN
    CALL_FORM('FORM_LIVROS', NO_HIDE, DO_REPLACE);
END;
```

### p_chamar_form_emprestimos
```plsql
PROCEDURE p_chamar_form_emprestimos IS
BEGIN
    CALL_FORM('FORM_EMPRESTIMOS', NO_HIDE, DO_REPLACE);
END;
```

### p_chamar_form_usuarios
```plsql
PROCEDURE p_chamar_form_usuarios IS
BEGIN
    CALL_FORM('FORM_USUARIOS', NO_HIDE, DO_REPLACE);
END;
```

### p_chamar_relatorio
```plsql
PROCEDURE p_chamar_relatorio(p_nome_relatorio VARCHAR2) IS
BEGIN
    CASE p_nome_relatorio
        WHEN 'LIVROS_CATEGORIA' THEN
            RUN_REPORT('REP_LIVROS_CATEGORIA');
        WHEN 'EMPRESTIMOS_PERIODO' THEN
            RUN_REPORT('REP_EMPRESTIMOS');
        WHEN 'INADIMPLENTES' THEN
            RUN_REPORT('REP_INADIMPLENTES');
        WHEN 'MAIS_EMPRESTADOS' THEN
            RUN_REPORT('REP_MAIS_EMPRESTADOS');
    END CASE;
END;
```

## Bloco de Informações (Canvas)

### Campos de Status
| Campo | Tipo | Descrição |
|-------|------|-----------|
| USUARIO_LOGADO | Text | Usuário atualmente logado |
| DATA_ACESSO | Date | Data do acesso |
| HORA_ATUAL | Text | Hora atual (atualizada por timer) |
| TOTAL_LIVROS | Number | Total de livros disponíveis |
| TOTAL_EMPRESTIMOS_ATIVOS | Number | Empréstimos ativos |
| TOTAL_ATRASADOS | Number | Empréstimos atrasados |

### Indicadores Visuais
- **Verde**: Sistema OK / Empréstimos em dia
- **Amarelo**: Atenção necessária
- **Vermelho**: Problemas / Atrasados

## Menus do Formulário

### Menu: Arquivo
```
+---------------------------+
| Arquivo                   |
+---------------------------+
|   Ctrl+N  Novo...         |
|   Ctrl+A  Abrir...        |
|   Ctrl+S  Salvar          |
|   ---------                |
|   Ctrl+Q  Sair            |
+---------------------------+
```

### Menu: Cadastros
```
+---------------------------+
| Cadastros                 |
+---------------------------+
|   Autores...         F2   |
|   Livros...          F3   |
|   Usuários...        F4   |
+---------------------------+
```

### Menu: Empréstimos
```
+---------------------------+
| Empréstimos               |
+---------------------------+
|   Novo Empréstimo   Ctrl+E |
|   Devolução...      Ctrl+D |
|   Renovação...      Ctrl+R |
|   ---------               |
|   Consulta...       F5    |
+---------------------------+
```

### Menu: Relatórios
```
+---------------------------+
| Relatórios                |
+---------------------------+
|   Livros por Categoria    |
|   Empréstimos por Período  |
|   Usuários Inadimplentes  |
|   Livros Mais Emprestados  |
|   ---------                |
|  urar...                  |
+---------------------------+
```

### Menu: Utilitários
```
+---------------------------+
| Utilitários               |
+---------------------------+
|   Verificar Dados         |
|   Auditoria               |
|   ---------                |
|   Sobre                  |
+---------------------------+
```

## Function Keys (Teclas de Função)

| Tecla | Função |
|-------|--------|
| F2 | Cadastro de Autores |
| F3 | Cadastro de Livros |
| F4 | Cadastro de Usuários |
| F5 | Consulta de Empréstimos |
| F6 | Relatórios |
| F7 | Utilitários |
| Ctrl+N | Novo registro |
| Ctrl+S | Salvar |
| Ctrl+Q | Sair |

## Paramêtros do Sistema

### PARAMETER
| Parâmetro | Tipo | Descrição |
|-----------|------|-----------|
| USUARIO_LOGADO | VARCHAR2 | Usuário atual |
| DATA_ACESSO | DATE | Data/hora do login |
| HORA_ATUAL | VARCHAR2 | Hora atual |
| TOTAL_LIVROS | NUMBER | Contador de livros |
| TOTAL_EMPRESTIMOS_ATIVOS | NUMBER | Contador de empréstimos |
| TOTAL_ATRASADOS | NUMBER | Contador de atrasados |

## Alertas do Sistema

### ALERTA_BEM_VINDO
```plsql
-- Mensagem de boas-vindas
DECLARE
BEGIN
    SHOW_ALERT('ALERTA_BEM_VINDO');
END;
```

### ALERTA_CONFIRMA_SAIR
```plklad
-- Confirmação para sair
DECLARE
    v_resp NUMBER;
BEGIN
    v_resp := SHOW_ALERT('ALERTA_CONFIRMA_SAIR');
    IF v_resp = ALERT_BUTTON1 THEN
        EXIT_FORM(NO_VALIDATE);
    END IF;
END;
```

## Dicas e Truques

### 1. Atalhos de Navegação
```plsql
-- Usar para navegação rápida
DO_KEY('ENTER_QUERY');    -- F7
DO_KEY('EXECUTE_QUERY');  -- F8
DO_KEY('NEXT_RECORD');    -- Down
DO_KEY('PREV_RECORD');    -- Up
```

### 2. Atualização de Dados
```plsql
-- Forçar atualização de tela
SYNCHRONIZE;
```

### 3. Tratamento de Erros
```plsql
-- Procedure de tratamento de erros
PROCEDURE p_tratar_erro IS
BEGIN
    IF FORM_TRIGGER_FAILURE THEN
        NULL;
    ELSIF SQLERRM LIKE '%ORA-%' THEN
        MESSAGE('Erro banco de dados: ' || SQLERRM);
    ELSE
        MESSAGE('Erro: ' || SQLERRM);
    END IF;
END;
```

## Boas Práticas de Implementação

### 1. Segurança
- Validar permissões do usuário em cada formulário
- Registrar auditoria de acessos
- Usar senhas fortes

### 2. Performance
- Usar consultasparametrizadas
- Evitar SELECT INTO em loops
- Fechar cursores explicitamente

### 3. Usabilidade
- Mensagens claras e objetivas
- Confirmar operações importantes
- Oferecer ajuda contextual

### 4. Manutenção
- Documentar todos os triggers
- Usar nomenclatura consistente
- Modularizar código em packages

## Fluxo de Login

```
+---------------------------+
|     TELA DE LOGIN         |
+---------------------------+
|                           |
|   [Logo da Empresa]       |
|                           |
|   Usuário: [___________]  |
|   Senha:   [***********]  |
|                           |
|        [Entrar]          |
|                           |
+---------------------------+
```

### WHEN-NEW-LOGIN-INSTANCE (Login)
```plsql
-- Valida credenciais
DECLARE
    v_senha VARCHAR2(100);
BEGIN
    SELECT senhas INTO v_senha
    FROM usuarios
    WHERE usuario = :LOGIN.USUARIO;
    
    IF v_senha = :LOGIN.SENHA THEN
        -- Login válido
        :PARAMETER.USUARIO_LOGADO := :LOGIN.USUARIO;
        OPEN_FORM('FORM_PRINCIPAL');
    ELSE
        -- Senha incorreta
        MESSAGE('Senha incorreta!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        MESSAGE('Usuário não encontrado!');
        RAISE FORM_TRIGGER_FAILURE;
END;
```

## Checklist de Implementação

- [ ] Criar formulário principal (Non-Data Block)
- [ ] Configurar canvas com menu
- [ ] Criar botões de navegação
- [ ] Implementar procedures de chamada de forms
- [ ] Configurar menus toolbar
- [ ] Adicionar timer para atualização de status
- [ ] Implementar sistema de login
- [ ] Configurar alerts do sistema
- [ ] Testar navegação entre forms
- [ ] Documentar teclas de atalho

## Códigos de Erro

- `-20901`: Usuário não autorizado
- `-20902`: Sessão expirada
- `-20903`: Formulário não encontrado
- `-20904`: Erro ao abrir formulário

