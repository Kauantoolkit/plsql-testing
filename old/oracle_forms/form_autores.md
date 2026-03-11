# Especificação do Formulário de Autores

## Visão Geral
Formulário para cadastro e manutenção de informações de autores da biblioteca.

## Estrutura do Formulário

### Bloco de Dados: AUTORES
| Campo | Tipo | Obrigatório | Descrição |
|-------|------|-------------|-----------|
| ID_AUTOR | Number | Sim (PK) | Identificador único do autor |
| NOME | Text(200) | Sim | Nome completo do autor |
| NACIONALIDADE | Text(100) | Não | Nacionalidade do autor |
| DATA_NASCIMENTO | Date | Não | Data de nascimento |
| BIOGRAFIA | Text Area | Não | Biografia do autor |
| DATA_CADASTRO | Date | Sim | Data de cadastro (automático) |
| ATIVO | Checkbox | Sim | Autor ativo/inativo |

### Propriedades do Bloco
- **Tipo de Consulta**: Single Record
- **Modo de Entrada**: Enter Query / Auto-Query
- **Número de Registros Exibidos**: 1

## Controles do Formulário

### Botões de Ação
| Botão | Função | Atalho |
|-------|--------|--------|
| [Inserir] | Cria novo registro em branco | Ctrl+I |
| [Salvar] | Salva as alterações | Ctrl+S |
| [Excluir] | Remove o registro atual | Ctrl+X |
| [Consultar] | Entra em modo de consulta | Ctrl+F |
| [Executar] | Executa a consulta | Ctrl+E |
| [Sair] | Fecha o formulário | Ctrl+Q |

### Botões de Navegação
| Botão | Função |
|-------|--------|
| [Primeiro] | Primeiro registro |
| [Anterior] | Registro anterior |
| [Próximo] | Próximo registro |
| [Último] | Último registro |

### Botões de Funcionalidade
| Botão | Função |
|-------|--------|
| [Livros do Autor] | Abre lista de livros do autor selecionado |
| [Buscar] | Busca autor por nome |

## Código PLSQL do Formulário

### WHEN-NEW-RECORD-INSTANCE
```plsql
-- Define valores padrão para novos registros
DECLARE
    v_bloco VARCHAR2(30) := 'AUTORES';
BEGIN
    IF :SYSTEM.RECORD_STATUS = 'NEW' THEN
        :AUTORES.DATA_CADASTRO := SYSDATE;
        :AUTORES.ATIVO := 1;
    END IF;
END;
```

### WHEN-VALIDATE-RECORD
```plsql
-- Validações antes de salvar
DECLARE
BEGIN
    -- Valida nome obrigatório
    IF :AUTORES.NOME IS NULL THEN
        MESSAGE('Nome do autor é obrigatório!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
    
    -- Valida data de nascimento não futura
    IF :AUTORES.DATA_NASCIMENTO > SYSDATE THEN
        MESSAGE('Data de nascimento não pode ser futura!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
END;
```

### KEY-ENTQRY (Ctrl+F)
```plsql
-- Configura modo de consulta
DECLARE
BEGIN
    ENTER_QUERY;
    :SYSTEM.MESSAGE_LEVEL := 25;
END;
```

### KEY-COMMIT (Ctrl+S)
```plлов
-- Salva alterações
DECLARE
BEGIN
    COMMIT_FORM;
    MESSAGE('Autor salvo com sucesso!');
END;
```

## Campos Calculados (Computed Fields)

### IDADE_AUTOR
- **Fórmula**: Calcula idade baseado na DATA_NASCIMENTO
- **Tipo**: Number

## Relationships (Relacionamentos)

### Relação com LIVROS_AUTORES
- **Tipo**: Master-Detail
- **Bloco Pai**: AUTORES
- **Bloco Filho**: LIVROS_AUTORES
- **Condição de Join**: AUTORES.ID_AUTOR = LIVROS_AUTORES.ID_AUTOR
- **Comportamento**: Cascade Delete

## Alertas e Mensagens

| Código | Tipo | Mensagem |
|--------|------|----------|
| 00001 | Error | Nome do autor é obrigatório! |
| 00002 | Error | Data de nascimento inválida! |
| 00003 | Error | Não foi possível excluir autor com livros cadastrados! |
| 00004 | Success | Autor salvo com sucesso! |
| 00005 | Confirm | Deseja realmente excluir este autor? |

## Validações de Negócio

1. **Nome Único**: O nome do autor não pode estar duplicado
2. **Data de Nascimento**: Não pode ser futura, não pode ser anterior a 1800
3. **Exclusão**: Autor com livros associados não pode ser excluído (inativar instead)

## Sugestões de Layout

```
+----------------------------------------------------------+
|  CADASTRO DE AUTORES                                     |
+----------------------------------------------------------+
|  Código: [__________]                                    |
|  Nome:   [________________________________________]      |
|  Nacionalidade: [________________________]                |
|  Data de Nascimento: [____/__/____]                      |
|                                                          |
|  Biografia:                                              |
|  +----------------------------------------------------+  |
|  |                                                    |  |
|  |                                                    |  |
|  +----------------------------------------------------+  |
|                                                          |
|  Data de Cadastro: [____/__/____]                        |
|  Ativo: [X] Sim  ( ) Não                                |
|                                                          |
+----------------------------------------------------------+
|  [Inserir] [Salvar] [Excluir] [Consultar] | [Sair]      |
+----------------------------------------------------------+
```

## Atalhos do Teclado

| Atalho | Função |
|--------|--------|
| F2 | Consulta por nome |
| F3 | Lista todos os autores |
| F4 | Inativa autor |
| Ctrl+I | Novo registro |
| Ctrl+S | Salvar |
| Ctrl+Q | Sair |

## Fluxo de Operação

### Inserir Novo Autor
1. Usuário clica em [Inserir] ou pressiona Ctrl+I
2. Formulário limpa campos e posiciona em novo registro
3. Usuário preenche os dados
4. Usuário clica em [Salvar] ou pressiona Ctrl+S
5. Trigger WHEN-VALIDATE-RECORD executa validações
6. Se válido, COMMIT_FORM é executado
7. Trigger de auditoria registra a operação

### Consultar Autor
1. Usuário pressiona Ctrl+F
2. Formulário entra em modo de consulta
3. Usuário informa critérios de busca
4. Usuário pressiona Ctrl+E (Executar)
5. Formulário exibe resultados

### Editar Autor
1. Usuário navega até o registro desejado
2. Usuário modifica os campos necessários
3. Usuário salva as alterações
4. Auditoria registra a alteração

## Exemplo de Procedure de Busca

```plsql
PROCEDURE p_buscar_autor IS
    v_nome VARCHAR2(200);
BEGIN
    v_nome := SHOW_LOV('LOV_AUTORES');
    IF v_nome IS NOT NULL THEN
        GO_BLOCK('AUTORES');
        ENTER_QUERY;
        :AUTORES.NOME := v_nome;
        EXECUTE_QUERY;
    END IF;
END;
```

## Dicas de Implementação

1. **性能**: Criar índice em NOME para consultas mais rápidas
2. **UX**: Usar lov (List of Values) para nacionalidade
3. **Validação**: Usar triggers para validações no lado do cliente
4. **Auditoria**: Usar triggers de banco para auditoria completa

## Códigos de Erro PLSQL

- `-20001`: Data de nascimento futura não permitida
- `-20002`: Data de nascimento muito antiga
- `-20003`: Autor não encontrado
- `-20004`: Autor com livros associados

## Referências

- **Tabela Base**: AUTORES
- **Sequence**: SEQ_AUTORES
- **Package**: PKG_AUTORES

