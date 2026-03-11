# Especificação do Formulário de Livros

## Visão Geral
Formulário para cadastro e manutenção de informações de livros da biblioteca.

## Estrutura do Formulário

### Bloco de Dados: LIVROS
| Campo | Tipo | Obrigatório | Descrição |
|-------|------|-------------|-----------|
| ID_LIVRO | Number | Sim (PK) | Identificador único do livro |
| TITULO | Text(300) | Sim | Título do livro |
| ISBN | Text(20) | Não | Código ISBN |
| ANO_PUBLICACAO | Number(4) | Não | Ano de publicação |
| EDICAO | Text(50) | Não | Número da edição |
| EDITORA | Text(150) | Não | Nome da editora |
| QUANTIDADE_TOTAL | Number(5) | Sim | Total de exemplares |
| QUANTIDADE_DISPONIVEL | Number(5) | Sim | Exemplares disponíveis |
| LOCALIZACAO | Text(100) | Não | Localização na biblioteca |
| CATEGORIA | Text(100) | Não | Categoria/Gênero |
| DATA_CADASTRO | Date | Sim | Data de cadastro |
| ATIVO | Checkbox | Sim | Livro ativo/inativo |

### Bloco de Dados: LIVROS_AUTORES (Detail)
| Campo | Tipo | Descrição |
|-------|------|-----------|
| ID_LIVRO | Number | FK para livros |
| ID_AUTOR | Number | FK para autores |
| NOME_AUTOR | Text | Nome do autor (join) |

### Propriedades do Bloco
- **Tipo de Consulta**: Single Record / Multi-Record
- **Número de Registros Exibidos**: 1 (ou 10 para lista)

## Controles do Formulário

### Botões de Ação
| Botão | Função | Atalho |
|-------|--------|--------|
| [Inserir] | Cria novo registro | Ctrl+I |
| [Salvar] | Salva alterações | Ctrl+S |
| [Excluir] | Remove registro | Ctrl+X |
| [Copiar] | Copia dados para novo registro | |
| [Consultar] | Modo consulta | Ctrl+F |
| [Sair] | Fecha formulário | Ctrl+Q |

### Botões de Busca
| Botão | Função | LOV Associado |
|-------|--------|---------------|
| [Buscar Título] | Busca por título | LOV_TITULOS |
| [Buscar ISBN] | Busca por ISBN | LOV_ISBN |
| [Buscar Categoria] | Filtra por categoria | LOV_CATEGORIAS |

### Botões de Funcionalidade
| Botão | Função |
|-------|--------|
| [Autores] | Gerencia autores do livro |
| [Empréstimos] | Ver histórico de empréstimos |
| [Imprimir Etiqueta] | Imprime etiqueta de localização |

## Código PLSQL do Formulário

### WHEN-NEW-RECORD-INSTANCE
```plsql
-- Configura valores padrão
DECLARE
BEGIN
    IF :SYSTEM.RECORD_STATUS = 'NEW' THEN
        :LIVROS.DATA_CADASTRO := SYSDATE;
        :LIVROS.QUANTIDADE_TOTAL := 1;
        :LIVROS.QUANTIDADE_DISPONIVEL := 1;
        :LIVROS.ATIVO := 1;
    END IF;
END;
```

### WHEN-VALIDATE-RECORD
```plsql
-- Validações do livro
DECLARE
BEGIN
    -- Título obrigatório
    IF :LIVROS.TITULO IS NULL THEN
        MESSAGE('Título é obrigatório!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
    
    -- Quantidade total deve ser positiva
    IF :LIVROS.QUANTIDADE_TOTAL < 1 THEN
        MESSAGE('Quantidade total deve ser pelo menos 1!');
        RAISE FORM_TRIGGER_FAILURE;
    END IF;
    
    -- ISBN único
    IF :LIVROS.ISBN IS NOT NULL THEN
        IF NOT f_valida_isbn_unico(:LIVROS.ISBN, :LIVROS.ID_LIVRO) THEN
            MESSAGE('ISBN já cadastrado para outro livro!');
            RAISE FORM_TRIGGER_FAILURE;
        END IF;
    END IF;
END;
```

### PRE-INSERT
```plsql
-- Gera ID automaticamente
BEGIN
    :LIVROS.ID_LIVRO := SEQ_LIVROS.NEXTVAL;
END;
```

### POST-QUERY
```plsql
-- Carrega informações adicionais após consulta
DECLARE
    v_nome_autor VARCHAR2(200);
BEGIN
    SELECT LISTAGG(a.nome, ', ') WITHIN GROUP (ORDER BY a.nome)
    INTO v_nome_autor
    FROM autores a
    JOIN livros_autores la ON a.id_autor = la.id_autor
    WHERE la.id_livro = :LIVROS.ID_LIVRO;
    
    :BLOCO_AUX.AUTORES := v_nome_autor;
END;
```

## Campos Calculados

### STATUS_LIVRO
```plsql
-- Determina status do livro
IF :LIVROS.QUANTIDADE_DISPONIVEL = 0 THEN
    RETURN 'EMPRESTADO';
ELSIF :LIVROS.QUANTIDADE_DISPONIVEL < :LIVROS.QUANTIDADE_TOTAL THEN
    RETURN 'PARCIALMENTE DISPONIVEL';
ELSE
    RETURN 'DISPONIVEL';
END IF;
```

### PERCENTUAL_DISPONIVEL
```plsql
-- Calcula percentual de exemplares disponíveis
(:LIVROS.QUANTIDADE_DISPONIVEL / :LIVROS.QUANTIDADE_TOTAL) * 100
```

## Relationships (Relacionamentos)

### Relação 1: Master-Detail com LIVROS_AUTORES
- **Bloco Pai**: LIVROS
- **Bloco Filho**: LIVROS_AUTORES
- **Join**: LIVROS.ID_LIVRO = LIVROS_AUTORES.ID_LIVRO

### Relação 2: Master-Detail com EMPRESTIMOS
- **Bloco Pai**: LIVROS
- **Bloco Filho**: EMPRESTIMOS
- **Join**: LIVROS.ID_LIVRO = EMPRESTIMOS.ID_LIVRO

## Validações de Negócio

1. **ISBN Único**: Não pode haver dois livros com mesmo ISBN
2. **Quantidade Disponível**: Não pode ser maior que quantidade total
3. **Quantidade Disponível**: Não pode ser negativa
4. **Ano de Publicação**: Deve ser entre 1000 e ano atual + 1

## LOVs (List of Values)

### LOV_TITULOS
```sql
SELECT titulo, id_livro 
FROM livros 
WHERE ativo = 1 
ORDER BY titulo
```

### LOV_CATEGORIAS
```sql
SELECT DISTINCT categoria 
FROM livros 
WHERE categoria IS NOT NULL 
ORDER BY categoria
```

### LOV_AUTORES_LIVRO
```sql
SELECT nome, id_autor 
FROM autores 
WHERE ativo = 1 
ORDER BY nome
```

## Alertas e Mensagens

| Código | Tipo | Mensagem |
|--------|------|----------|
| 00010 | Error | Título é obrigatório! |
| 00011 | Error | ISBN já cadastrado! |
| 00012 | Error | Quantidade inválida! |
| 00013 | Warning | Livro sem exemplares disponíveis! |
| 00020 | Success | Livro salvo com sucesso! |

## Sugestão de Layout

```
+------------------------------------------------------------------+
|  CADASTRO DE LIVROS                                              |
+------------------------------------------------------------------+
|  Código: [_________]  ISBN: [________________]                    |
|  Título: [_______________________________________________]        |
|  Autor(es): [___________________________________________] [>>]  |
|                                                                  |
|  Ano: [____]  Edição: [___________]  Editora: [_____________]   |
|                                                                  |
|  Categoria: [____________________] [ LOV ]                       |
|  Localização: [___________________]                              |
|                                                                  |
|  Quantidade Total:  [___]                                        |
|  Disponíveis:      [___]  Status: [DISPONÍVEL]                   |
|                                                                  |
|  Data Cadastro: [____/__/____]                                   |
|  Ativo: (X) Sim  ( ) Não                                        |
|                                                                  |
+------------------------------------------------------------------+
|  [Inserir] [Salvar] [Excluir] [Consultar] | [Autores] | [Sair] |
+------------------------------------------------------------------+
```

## Atalhos do Teclado

| Atalho | Função |
|--------|--------|
| F2 | Busca por título |
| F3 | Lista todos os livros |
| F4 | Busca por ISBN |
| F5 | Lista por categoria |
| Ctrl+A | Adicionar autor |
| Ctrl+E | Executar consulta |

## Procedures Úteis

### p_buscar_livro_por_titulo
```plsql
PROCEDURE p_buscar_livro_por_titulo IS
    v_titulo VARCHAR2(300);
BEGIN
    v_titulo := :PARAMETER.BUSCA_TITULO;
    GO_BLOCK('LIVROS');
    ENTER_QUERY;
    :LIVROS.TITULO := v_titulo || '%';
    EXECUTE_QUERY;
END;
```

### p_atualizar_disponibilidade
```plsql
PROCEDURE p_atualizar_disponibilidade IS
BEGIN
    IF :LIVROS.QUANTIDADE_DISPONIVEL < 0 THEN
        :LIVROS.QUANTIDADE_DISPONIVEL := 0;
    ELSIF :LIVROS.QUANTIDADE_DISPONIVEL > :LIVROS.QUANTIDADE_TOTAL THEN
        :LIVROS.QUANTIDADE_DISPONIVEL := :LIVROS.QUANTIDADE_TOTAL;
    END IF;
END;
```

## Integração com Package PKG_LIVROS

O formulário pode utilizar as funções do package para validações avançadas:

```plsql
-- Verificar se livro tem exemplares disponíveis
IF NOT PKG_LIVROS.verificar_disponibilidade_livro(:LIVROS.ID_LIVRO) THEN
    MESSAGE('Livro sem exemplares disponíveis!');
    RAISE FORM_TRIGGER_FAILURE;
END IF;

-- Listar livros por categoria
DECLARE
    v_lista SYS.ODCIVARCHAR2LIST;
BEGIN
    v_lista := PKG_LIVROS.listar_livros_por_categoria(:LIVROS.CATEGORIA);
    -- Processar lista
END;
```

## Dicas de Implementação

1. **Índices**: Criar índices em TITULO, ISBN, CATEGORIA
2. **Desempenho**: Usar consulta parametrizada para grandes volumes
3. **UX**: Usar botões de cores diferentes para ações distintas
4. **Validação**: Sempre validar no cliente E no servidor

## Códigos de Erro

- `-20001`: Livro não encontrado
- `-20010`: Livro sem disponibilidade
- `-20011`: ISBN duplicado
- `-20012`: Quantidade inválida

