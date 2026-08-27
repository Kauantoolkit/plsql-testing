# Script PowerShell: DIAGNÓSTICO COMPLETO + ERROS
# Combina mostrar_erros.sql + diagnostico_completo.ps1

$oracleHome = 'D:\banco_oracle\dbhomeXE'
$usuario = 'system'
$senha = 'root'
$banco = 'xe'
$sqlplus = "$oracleHome\bin\sqlplus.exe"

Write-Host "🔍 STATUS DO SISTEMA BIBLIOTECA" -ForegroundColor Cyan

# 1. Erros de compilação
Write-Host "`n📋 ERROS PLSQL:" -ForegroundColor Yellow
& $sqlplus -s "$usuario/$senha@$banco" "@..\mostrar_erros.sql"

# 2. Status tabelas principais
Write-Host "`n📊 STATUS TABELAS:" -ForegroundColor Yellow
& $sqlplus -s "$usuario/$senha@$banco" << EOF
SET PAGESIZE 20
SELECT 'USUARIOS' tab, COUNT(*) total FROM usuarios WHERE ativo=1
UNION ALL SELECT 'LIVROS', COUNT(*) FROM livros WHERE ativo=1
UNION ALL SELECT 'AUTORES', COUNT(*) FROM autores
UNION ALL SELECT 'EMPRESTIMOS ATIVOS', COUNT(*) FROM emprestimos WHERE status='ATIVO'
UNION ALL SELECT 'PERFIS', COUNT(*) FROM perfis
UNION ALL SELECT 'SENHAS', COUNT(*) FROM senhas_usuarios;
EOF

# 3. Teste auth rápido
Write-Host "`n🧪 TESTE AUTH (joao.silva@email.com / 123456):" -ForegroundColor Yellow
& $sqlplus -s "$usuario/$senha@$banco" "@..\scripts\test-auth.sql"

Write-Host "`n✅ Diagnóstico concluído!" -ForegroundColor Green

