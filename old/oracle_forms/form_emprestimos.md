# Especificação do Formulário de Empréstimos

## Visão Geral
Formulário para gerenciamento de empréstimos e devoluções de livros da biblioteca.

## Estrutura do Formulário

### Bloco de Dados: EMPRESTIMOS
| Campo | Tipo | Obrigatório | Descrição |
|-------|------|-------------|-----------|
| ID_EMPRESTIMO | Number | Sim (PK) | Identificador do empréstimo |
| ID_USUARIO | Number | Sim (FK) | ID do usuário |
| NOME_USUARIO | Text | Não | Nome do usuário (join) |
| ID_LIVRO | Number | Sim (FK) | ID do livro |
| TITULO_LIVRO | Text | Não | Título do livro (join) |
| DATA_EMPRESTIMO | Date | Sim | Data do empréstimo |
| DATA_DEVOLUCAO_PREVISTA | Date | Sim | Data prevista de devolução |
| DATA_DEVOLUCAO_REAL | Date | Não | Data real da devolução |
| STATUS | Text | Sim | Status do empréstimo |
| OBSERVACOES | Text Area | Não | Observações |

### Bloco de Dados: USUARIOS (LookUp)
| Campo | Tipo | Descrição |
|-------|------|-----------|
| ID_USUARIO | Number | ID do usuário |
| NOME | Text | Nome do usuário |
| TIPO_USUARIO | Text | Tipo (ALUNO, PROFESSOR, FUNCIONARIO) |
| QTD_EMPRESTIMOS_ATIVOS | Number | Quantidade de empréstimos ativos |

### Propriedades do Bloco
- **Tipo de Consulta**: Multi-Record
- **Número de Registros Exibidos**: 10

## Controles do Formulário

### Botões de Ação
| Botão | Função | Atalho |
|-------|--------|--------|
| [Novo Empréstimo] | Registra novo empréstimo | Ctrl+N |
| [Devolução] | Registra devolução | Ctrl+D |
| [Renovar] | Renova prazo | Ctrl+R |
| [Consultar] | Modo consulta | Ctrl+F |
| [Atualizar] | Atualiza lista | F5 |
| [Sair] | Fecha formulário | Ctrl+Q |

### Campos de Busca
| Campo | Função |
|-------|--------|
| [Buscar por Usuário] | Filtra empréstimos do usuário |
| [Buscar por Livro] | Filtra empréstimos do livro |
| [Status] | Filtra por status |
| [Período] | Filtra por período |

### Abas do Formulário
1. **Empréstimos Ativos**: Lista de empréstimos correntes
2. **Histórico**: Histórico completo de empréstimos
3. **Atrasados**: Lista de empréstimos em atraso
4. **Relatórios**: Relatórios e estatísticas

## Código PLSQL do Formulário

### WHEN-NEW-RECORD-INSTANCE
```plsql
-- Configura valores padrão para novo empréstimo
DECLARE
    v_prazo NUMBER;
BEGIN
    IF :SYSTEM.RECORD_STATUS = 'NEW' THEN
        :EMPRESTIMOS.DATA_EMPRESTIMO := SYSDATE;
        :EMPRESTIMOS.STATUS := 'ATIVO';
        
        -- Define prazo conforme tipo de usuário
        SELECT CASE u.tipo_usuario
                   WHEN 'PROFESSOR' THEN 14
                   WHEN 'FUNCIONARIO' THEN 7
                   ELSE 7
               END INTO v_prazo
        FROM usuarios u
        WHERE u.id_usuario = :EMPRESTIMOS.ID_USUARIO;
        
        :EMPRESTIMOS.DATA_DEVOLUCAO_PREVISTA := SYSDATE + v_prazo;
    END IF;
END;
```

### WHEN-VALIDATE-RECORD
```plsql
-- Validações antes de salvar empréstimo
DECLARE
    v_disponivel NUMBER;
BEGIN
    -- Usuário obrigatório
    IF :EMPRESTIMOS.ID_USUARIO IS NULL THEN
        MESSAGE('Selecione um usuário!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
    
    -- Livro obrigatório
    IF :EMPRESTIMOS.ID_LIVRO IS NULL THEN
        MESSAGE('Selecione um livro!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
    
    -- Verificar disponibilidade do livro
    SELECT quantidade_disponivel INTO v_disponivel
    FROM livros
    WHERE id_livro = :EMPRESTIMOS.ID_LIVRO;
    
    IF v_disponivel < 1 THEN
        MESSAGE('Livro não disponível para empréstimo!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
    
    -- Data de devolução prevista deve ser futura
    IF :EMPRESTIMOS.DATA_DEVOLUCAO_PREVISTA <= SYSDATE THEN
        MESSAGE('Data de devolução prevista deve ser futura!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
END;
```

### POST-QUERY
```plsql
-- Carrega informações do usuário e livro após consulta
BEGIN
    -- Buscar nome do usuário
    SELECT u.nome INTO :EMPRESTIMOS.NOME_USUARIO
    FROM usuarios u
    WHERE u.id_usuario = :EMPRESTIMOS.ID_USUARIO;
    
    -- Buscar título do livro
    SELECT l.titulo INTO :EMPRESTIMOS.TITULO_LIVRO
    FROM livros l
    WHERE l.id_livro = :EMPRESTIMOS.ID_LIVRO;
    
    -- Atualizar status se estiver atrasado
    IF :EMPRESTIMOS.STATUS = 'ATIVO' AND 
       :EMPRESTIMOS.DATA_DEVOLUCAO_PREVISTA < SYSDATE THEN
        :EMPRESTIMOS.STATUS := 'ATRASADO';
    END IF;
END;
```

## Campos Calculados

### DIAS_ATRASO
```plsql
-- Calcula dias de atraso
DECLARE
BEGIN
    IF :EMPRESTIMOS.STATUS = 'ATIVO' AND 
       :EMPRESTIMOS.DATA_DEVOLUCAO_PREVISTA < SYSDATE THEN
        RETURN TRUNC(SYSDATE - :EMPRESTIMOS.DATA_DEVOLUCAO_PREVISTA);
    ELSE
        RETURN 0;
    END IF;
END;
```

### VALOR_MULTA
```plsql
-- Calcula multa por atraso (R$ 1,00 por dia)
DECLARE
    vo NUMBER;
_dias_atrasBEGIN
    v_dias_atraso := DIAS_ATRASO;
    IF v_dias_atraso > 0 THEN
        RETURN v_dias_atraso * 1.00;
    ELSE
        RETURN 0;
    END IF;
END;
```

### DIAS_RESTANTES
```plsql
-- Dias restantes para devolução
DECLARE
BEGIN
    IF :EMPRESTIMOS.STATUS = 'ATIVO' THEN
        RETURN TRUNC(:EMPRESTIMOS.DATA_DEVOLUCAO_PREVISTA - SYSDATE);
    ELSE
        RETURN 0;
    END IF;
END;
```

### STATUS_FORMATADO
```plsql
-- Retorna status formatado com cores
CASE :EMPRESTIMOS.STATUS
    WHEN 'ATIVO' THEN 'Emprestimo Ativo'
    WHEN 'DEVOLVIDO' THEN 'Devolvido'
    WHEN 'ATRASADO' THEN 'ATRASADO'
    ELSE :EMPRESTIMOS.STATUS
END CASE
```

## Procedures de Ação

### p_registrar_emprestimo
```plsql
PROCEDURE p_registrar_emprestimo IS
BEGIN
    -- Chama package do banco
    PKG_EMPRESTIMOS.registrar_emprestimo(
        p_id_usuario => :EMPRESTIMOS.ID_USUARIO,
        p_id_livro => :EMPRESTIMOS.ID_LIVRO,
        p_observacoes => :EMPRESTIMOS.OBSERVACOES
    );
    
    MESSAGE('Emprestimo registrado com sucesso!');
    COMMIT_FORM;
EXCEPTION
    WHEN OTHERS THEN
        MESSAGE('Erro: ' || SQLERRM);
        RAISE FORM_TRIGGER_FAILURE;
END;
```

### p_registrar_devolucao
```plsql
PROCEDURE p_registrar_devolucao IS
    v_multa NUMBER;
BEGIN
    -- Calcula multa antes de devolver
    v_multa := PKG_EMPRESTIMOS.calcular_multa_atraso(:EMPRESTIMOS.ID_EMPRESTIMO);
    
    IF v_multa > 0 THEN
        -- Pergunta se deseja continuar com a devolução
        IF SHOW_ALERT('MULTA')=ALERT_BUTTON1 THEN
            NULL;
        ELSE
            RAISE FORM_TRIGGER_FAILURE;
        END IF;
    END IF;
    
    -- Registra devolução
    PKG_EMPRESTIMOS.registrar_devolucao(
        p_id_emprestimo => :EMPRESTIMOS.ID_EMPRESTIMO,
        p_observacoes => :EMPRESTIMOS.OBSERVACOES
    );
    
    MESSAGE('Devolucao registrada!');
    COMMIT_FORM;
END;
```

### p_renovar_emprestimo
```plsql
PROCEDURE p_renovar_emprestimo IS
    v_dias NUMBER := 7;
BEGIN
    -- Solicita quantidade de dias para renovação
    v_dias := SHOW_NUMBER_LOV('LOV_DIAS_RENOVACAO');
    
    PKG_EMPRESTIMOS.renovar_emprestimo(
        p_id_emprestimo => :EMPRESTIMOS.ID_EMPRESTIMO,
        p_dias_adicionais => v_dias
    );
    
    MESSAGE('Emprestimo renovado!');
    COMMIT_FORM;
END;
```

## LOVs (List of Values)

### LOV_USUARIOS
```sql
SELECT id_usuario, nome, tipo_usuario, cpf
FROM usuarios
WHERE ativo = 1
ORDER BY nome
```

### LOV_LIVROS_DISPONIVEIS
```sql
SELECT id_livro, titulo, isbn, quantidade_disponivel
FROM livros
WHERE quantidade_disponivel > 0 AND ativo = 1
ORDER BY titulo
```

### LOV_EMPRESTIMOS_USUARIO
```sql
SELECT e.id_emprestimo, l.titulo, e.data_emprestimo, e.status
FROM emprestimos e
JOIN livros l ON e.id_livro = l.id_livro
WHERE e.id_usuario = :PARAMETER.ID_USUARIO
ORDER BY e.data_emprestimo DESC
```

## Validações de Negócio

1. **Usuário Ativo**: Usuário deve estar ativo para fazer empréstimo
2. **Limite de Livros**: Aluno (3), Professor (5), Funcionário (3)
3. **Empréstimo Ativo**: Usuário não pode ter empréstimo ativo do mesmo livro
4. **Dívidas**: Usuário com multas pendentes não pode fazer empréstimo

## Regras de Prazo

| Tipo de Usuário | Prazo Máximo | Renovação Máxima |
|-----------------|--------------|------------------|
| ALUNO | 7 dias | 2x |
| PROFESSOR | 14 dias | 3x |
| FUNCIONARIO | 7 dias | 2x |

## Alertas e Mensagens

| Código | Tipo | Mensagem |
|--------|------|----------|
| 00020 | Error | Selecione um usuário! |
| 00021 | Error | Selecione um livro! |
| 00022 | Error | Livro não disponível! |
| 00023 | Error | Usuário com multas pendentes! |
| 00024 | Warning | Livro com atraso! |
| 00030 | Confirm | Registrar devolução? |
| 00031 | Confirm | Renovar empréstimo? |
| 00040 | Success | Empréstimo registrado! |

## Sugestão de Layout

```
+------------------------------------------------------------------+
|  CONTROLE DE EMPRÉSTIMOS                                        |
+------------------------------------------------------------------+
|  Usuário: [_____________] [LOV]  Tipo: [ALUNO]                  |
|                                                                  |
+------------------------------------------------------------------+
|  ID  | Livro              | Data Emp. | Data Prev. | Status     |
+------------------------------------------------------------------+
|  001 | Dom Casmurro       | 10/01/24 | 17/01/24   | ATIVO      |
|  002 | Iracema            | 05/01/24 | 12/01/24   | ATRASADO   |
|  ... | ...                | ...      | ...        | ...        |
+------------------------------------------------------------------+
|                                                                  |
|  Detalhes do Empréstimo Selecionado:                            |
|  +------------------------------------------------------------+  |
|  | Data Empréstimo:    [____/__/____]                        |  |
|  | Data Dev. Prevista: [____/__/____]                        |  |
|  | Data Dev. Real:     [____/__/____]                        |  |
|  | Dias Restantes:     [___]                                 |  |
|  | Dias Atraso:        [___]                                 |  |
|  | Multa:              R$ [____.__]                          |  |
|  | Observações:                                               |  |
|  | [_________________________________________________]       |  |
|  +------------------------------------------------------------+  |
|                                                                  |
+------------------------------------------------------------------+
|  [Novo Emp.] [Devolução] [Renovar] | [Atualizar] | [Sair]      |
+------------------------------------------------------------------+
```

## Atalhos do Teclado

| Atalho | Função |
|--------|--------|
| Ctrl+N | Novo empréstimo |
| Ctrl+D | Registrar devolução |
| Ctrl+R | Renovar |
| F5 | Atualizar lista |
| F6 | Ver atrasados |
| F7 | Ver histórico |

## Integração com Packages

### 调用 PKG_EMPRESTIMOS
```plsql
-- Listar empréstimos ativos
DECLARE
    v_cursor SYS_REFCURSOR;
    v_id_emprestimo NUMBER;
    v_nome VARCHAR2(200);
    v_titulo VARCHAR2(300);
BEGIN
    PKG_EMPRESTIMOS.listar_emprestimos_ativos(v_cursor);
    
    LOOP
        FETCH v_cursor INTO v_id_emprestimo, v_nome, v_titulo;
        EXIT WHEN v_cursor%NOTFOUND;
        -- Processar registro
    END LOOP;
    
    CLOSE v_cursor;
END;
```

### Consultar multas
```plsql
-- Verificar multas do usuário
DECLARE
    v_multa NUMBER;
BEGIN
    -- Buscar último empréstimo do usuário
    SELECT PKG_EMPRESTIMOS.calcular_multa_atraso(id_emprestimo)
    INTO v_multa
    FROM emprestimos
    WHERE id_usuario = :EMPRESTIMOS.ID_USUARIO
      AND status = 'ATIVO';
      
    IF v_multa > 0 THEN
        MESSAGE('Usuário possui multas pendentes: R$ ' || v_multa);
    END IF;
END;
```

## Relatórios do Formulário

### Relatório de Empréstimos por Período
- Parâmetros: Data Início, Data Fim
- Lista todos os empréstimos no período

### Relatório de Livros Mais Emprestados
- Lista livros por quantidade de empréstimos

### Relatório de Usuários Inadimplentes
- Lista usuários com atrasos

### Relatório de Multas
- Lista todas as multas geradas

## Dicas de Implementação

1. **性能**: Indexar colunas ID_USUARIO, ID_LIVRO, STATUS
2. **UX**: Destacar registros atrasados em vermelho
3. **Validação**: Verificar limites de empréstimo antes de registrar
4. **Automação**: Job para atualizar status para ATRASADO diariamente

