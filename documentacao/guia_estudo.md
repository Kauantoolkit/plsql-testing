# Guia de Estudo: PLSQL e Oracle Forms

## Introdução
Este guia apresenta uma sequência lógica de estudos para aprender PLSQL e Oracle Forms utilizando este projeto como base prática.

## Fase 1: Fundamentos de SQL e PLSQL

### 1.1 Conceitos Básicos de SQL
**Duração estimada:** 2 horas

**Tópicos a estudar:**
- SELECT, INSERT, UPDATE, DELETE
- Cláusulas WHERE, ORDER BY, GROUP BY
- JOINs (INNER, LEFT, RIGHT, FULL)
- Subqueries

**Prática:**
- Execute consultas nas tabelas criadas
- Teste diferentes tipos de JOINs
- Pratique com os dados de teste

**Exercícios sugeridos:**
```sql
-- Listar todos os autores ordenados por nome
SELECT * FROM autores ORDER BY nome;

-- Listar livros disponíveis com autor
SELECT l.titulo, a.nome AS autor 
FROM livros l
JOIN livros_autores la ON l.id_livro = la.id_livro
JOIN autores a ON la.id_autor = a.id_autor
WHERE l.quantidade_disponivel > 0;

-- Contar livros por categoria
SELECT categoria, COUNT(*) AS total
FROM livros
GROUP BY categoria;
```

### 1.2 Introdução ao PLSQL
**Duração estimada:** 4 horas

**Tópicos a estudar:**
- Estrutura básica de blocos PLSQL (DECLARE, BEGIN, EXCEPTION)
- Variáveis e tipos de dados
- Estruturas de controle (IF, CASE, LOOP)
- Cursor implícito e explícito

**Prática:**
- Crie blocos PLSQL anônimos simples
- Pratique com DBMS_OUTPUT.PUT_LINE

**Exemplo de bloco anônimo:**
```plsql
DECLARE
    v_nome autores.nome%TYPE;
BEGIN
    SELECT nome INTO v_nome
    FROM autores
    WHERE id_autor = 1;
    
    DBMS_OUTPUT.PUT_LINE('Autor: ' || v_nome);
END;
/
```

### 1.3 Procedures e Functions
**Duração estimada:** 4 horas

**Tópicos a estudar:**
- Diferença entre Procedure e Function
- Parâmetros IN, OUT, IN OUT
- RETURN em functions
- Sobrecarga de subprogramas

**Prática:**
- Analise os packages do projeto
- Crie procedures e functions simples

## Fase 2: Packages PLSQL Avançado

### 2.1 Criando Packages
**Duração estimada:** 3 horas

**Tópicos a estudar:**
- Estrutura de packages (SPECIFICATION e BODY)
- Variáveis públicas e privadas
- Inicialização de packages
- Dependencies

**Prática:**
- Estude o pacote `pacote_autores.sql`
- Identifique procedures, functions e variáveis

**Exercício:**
Crie um package para gerenciar usuários

### 2.2 Tratamento de Exceções
**Duração estimada:** 2 horas

**Tópicos a estudar:**
- Tipos de exceções (predefinidas, de sistema, de usuário)
- RAISE_APPLICATION_ERROR
- Bloco EXCEPTION
- Propagação de exceções

**Exemplo:**
```plsql
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Registro não encontrado');
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Mais de um registro encontrado');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro: ' || SQLERRM);
        RAISE;
```

### 2.3 Cursors e Ref Cursors
**Duração estimada:** 3 horas

**Tópicos a estudar:**
- Cursor explícito (FOR loop, OPEN-FETCH-CLOSE)
- Cursor com parâmetros
- Ref Cursor (SYS_REFCURSOR)
- Cursor expressions

**Prática:**
- Estude as procedures que usam cursores
- Implemente uma procedure com cursor

## Fase 3: Triggers

### 3.1 Conceitos de Triggers
**Duração estimada:** 3 horas

**Tópicos a estudo:**
- Tipos de triggers (DML, DDL, INSTEAD OF)
- BEFORE e AFTER triggers
- Triggers de nível de linha (FOR EACH ROW)
- Variáveis :OLD e :NEW

**Prática:**
- Analise os triggers de auditoria do projeto
- Crie um trigger para validar dados

**Exemplo:**
```plsql
CREATE OR REPLACE TRIGGER trg_valida_autor
BEFORE INSERT ON autores
FOR EACH ROW
BEGIN
    IF :NEW.nome IS NULL THEN
        RAISE_APPLICATION_ERROR(-20001, 'Nome é obrigatório');
    END IF;
END;
/
```

### 3.2 Triggers de Auditoria
**Duração estimada:** 2 horas

**Tópicos a estudar:**
- Criação de tabela de auditoria
- Registro de operações DML
- Captura de dados antigos e novos

**Prática:**
- Estude `triggers_auditoria.sql`
- Customize para suas necessidades

## Fase 4: Oracle Forms

### 4.1 Fundamentos do Oracle Forms
**Duração estimada:** 4 horas

**Tópicos a estudar:**
- Arquitetura do Oracle Forms
- Objetos do Forms (Blocks, Items, Canvases, Windows)
- Propriedades de objetos
- Modes de operação (Enter Query, Auto-Query)

**Prática:**
- Leia a documentação dos formulários
- Entenda a estrutura de cada form

### 4.2 Triggers do Forms
**Duração estimada:** 3 horas

**Tópicos a estudar:**
- Tipos de triggers (Key, When, Pre, Post)
- WHEN-NEW-RECORD-INSTANCE
- WHEN-VALIDATE-RECORD
- KEY-TRIGGERS (KEY-ENTQRY, KEY-COMMIT)

**Prática:**
- Estude os exemplos de código nos arquivos .md
- Pratique com os triggers listados

### 4.3 Lists of Values (LOVs)
**Duração estimada:** 2 horas

**Tópicos a estudar:**
- Criação de LOVs
- Record Groups
- LOVs dinâmicos

### 4.4 Relationships (Master-Detail)
**Duração estimada:** 2 horas

**Tópicos a estudo:**
- Tipos de relacionamento
- Coordination
- Isolation

## Fase 5: Integração PLSQL-Forms

### 5.1 Chamando PLSQL a partir do Forms
**Duração estimada:** 2 horas

**Tópicos a estudo:**
- CALL_FORM
_FORM
- NEW_FORM
- RUN- OPEN_REPORT

**Prática:**
- Estude as procedures de navegação no form principal

### 5.2 Passing Parameters
**Duração estimada:** 2 horas

**Tópicos a estudo:**
- Parâmetros globais
- Parâmetros de formulário
- Parâmetros de sistema

## Fase 6: Projeto Prático

### 6.1 Exercícios Sugeridos

**Nível 1: Básico**
1. Adicionar novo campo na tabela de autores
2. Criar nova procedure no package de livros
3. Criar novo trigger de validação

**Nível 2: Intermediário**
1. Criar novo módulo (ex: categorias de livro)
2. Implementar controle de multas
3. Adicionar novo relatório

**Nível 3: Avançado**
1. Criar formulário completo do zero
2. Implementar sistema de login
3. Adicionar integração com relatórios

### 6.2 Desafios

**Desafio 1: Sistema de Reservas**
- Criar tabela de reservas
- Implementar lógica de reserva de livros
- Criar formulário de reservas

**Desafio 2: Controle de Multas**
- Implementar cálculo de multas
- Criar tela de pagamento
- Gerar relatórios de inadimplentes

**Desafio 3: Módulo de Relatórios**
- Criar relatórios usando Oracle Reports
- Implementar parâmetros de data
- Adicionar gráficos

## Recursos Adicionais

### Documentação Oficial
- [Oracle Database PL/SQL Language Reference](https://docs.oracle.com/database/)
- [Oracle Forms Builder](https://docs.oracle.com/)

### Livros Recomendados
- "Oracle PLSQL Programming" - Steven Feuerstein
- "Oracle Forms Developer" - Various Authors

### Sites Úteis
- Oracle Technology Network (OTN)
- Oracle Docs
- Foros de discussão Oracle

## Ordem de Estudo Recomendada

```
Semana 1: SQL Básico + Blocos PLSQL
    │
Semana 2: Procedures e Functions + Packages
    │
Semana 3: Cursors + Exceções + Triggers
    │
Semana 4: Oracle Forms - Fundamentos
    │
Semana 5: Triggers de Forms + LOVs
    │
Semana 6: Integração + Projeto Final
```

## Dicas de Estudo

1. **Pratique sempre**: Execute os scripts e modifique-os
2. **Leia o código**: Estude os exemplos do projeto
3. **Documente**: Anote suas descobertas
4. **Pergunte**: Use fóruns quando tiver dúvidas
5. **Incremente**: Adicione novas funcionalidades ao projeto

## Contato e Suporte

Para dúvidas sobre este projeto:
1. Leia a documentação completa em `LEIAME.md`
2. Estude os scripts na pasta `plsql_objects/`
3. Analise os formulários na pasta `oracle_forms/`

---

Bom estudo!

