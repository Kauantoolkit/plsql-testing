-- ============================================================================
-- Script: 07_constraints_autenticacao.sql
-- Descrição: Constraints adicionais para autenticação
-- ============================================================================

-- Constraints SENHAS_USUARIOS
ALTER TABLE senhas_usuarios ADD CONSTRAINT chk_tentativas_falhas 
    CHECK (tentativas_falhas BETWEEN 0 AND 10);

-- Constraints SESSOES
ALTER TABLE sessoes ADD CONSTRAINT chk_sessao_ativo 
    CHECK (ativo IN (0,1));

ALTER TABLE sessoes ADD CONSTRAINT chk_sessao_expiracao 
    CHECK (expiracao > SYSDATE);

-- Constraints RESERVAS
ALTER TABLE reservas ADD CONSTRAINT chk_prioridade_reserva 
    CHECK (prioridade >= 1);

-- Constraints NOTIFICACOES  
ALTER TABLE notificacoes ADD CONSTRAINT chk_tipo_notificacao 
    CHECK (tipo_notificacao IN ('INFO','AVISO','URGENTE','MULTA'));

-- Unique composite reserva (usuario + livro)
ALTER TABLE reservas ADD CONSTRAINT uk_reserva_usuario_livro 
    UNIQUE (id_usuario, id_livro);

PRINT '✅ Constraints de autenticação aplicadas!'
/

