# Script PowerShell UNIFICADO para SETUP COMPLETO do projeto Biblioteca
# Fix: Syntax PowerShell corrigida (aspas + estrutura)

# Configuracao do Oracle (AJUSTE AQUI)
$oracleHome = 'D:\banco_oracle\dbhomeXE'
$usuario = 'system'
$senha = 'root'
$banco = 'xe'
$sqlplus = "$oracleHome\bin\sqlplus.exe"

# Verificar SQL*Plus
if (-not (Test-Path $sqlplus)) {
    Write-Host "ERRO: SQL*Plus nao encontrado: $sqlplus" -ForegroundColor Red
    Write-Host "Ajuste ORACLE_HOME!" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n=======================================" -ForegroundColor Cyan
Write-Host " SETUP COMPLETO - BIBLIOTECA" -ForegroundColor Cyan
Write-Host "=======================================" -ForegroundColor Cyan

# 1. BANCO DE DADOS
Write-Host "`n[1/4] Banco de Dados..." -ForegroundColor Yellow
$dbScripts = @(
    '..\banco_dados\01_criar_tabelas.sql',
    '..\banco_dados\02_sequencias.sql', 
    '..\banco_dados\03_constraints.sql',
    '..\banco_dados\04_inserir_dados_teste.sql',
    '..\banco_dados\05_criar_tabelas_autenticacao.sql',
    '..\banco_dados\06_sequencias_autenticacao.sql',
    '..\banco_dados\07_constraints_autenticacao.sql',
    '..\banco_dados\08_inserir_perfis_senhas_teste.sql'
)

foreach ($script in $dbScripts) {
    Write-Host "  $script" -ForegroundColor Gray
    & $sqlplus -s "$usuario/$senha@$banco" "@$script"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  OK" -ForegroundColor Green
    } else {
        Write-Host "  ERRO" -ForegroundColor Red
    }
}

# 2. PLSQL COMPILACAO
Write-Host "`n[2/4] Packages PLSQL..." -ForegroundColor Yellow
$plsqlScripts = @(
    '..\plsql_objects\pacote_autenticacao.sql',
    '..\plsql_objects\pacote_autorizacao.sql',
    '..\plsql_objects\pacote_usuarios.sql',
    '..\plsql_objects\pacote_autores.sql',
    '..\plsql_objects\pacote_livros.sql',
    '..\plsql_objects\pacote_emprestimos.sql',
    '..\plsql_objects\funcoes_utilitarias.sql',
    '..\plsql_objects\triggers_auditoria.sql'
)

foreach ($script in $plsqlScripts) {
    Write-Host "  $script" -ForegroundColor Gray
    & $sqlplus -s "$usuario/$senha@$banco" "@$script"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  COMPILADO" -ForegroundColor Green
    } else {
        Write-Host "  ERRO COMPILACAO" -ForegroundColor Red
    }
}

# 3. VERIFICACAO ERROS
Write-Host "`n[3/4] Verificacao..." -ForegroundColor Yellow
& $sqlplus -s "$usuario/$senha@$banco" "@..\mostrar_erros.sql"

# 4. TESTE AUTH
Write-Host "`n[4/4] Teste Autenticacao..." -ForegroundColor Yellow
& $sqlplus -s "$usuario/$senha@$banco" "@test-auth.sql"

Write-Host "`n=======================================" -ForegroundColor Green
Write-Host " SETUP OK! Projeto pronto." -ForegroundColor Green
Write-Host "=======================================" -ForegroundColor Green
Write-Host "`nProximos:" -ForegroundColor Cyan
Write-Host "  Frontend: .\start-frontend.ps1" -ForegroundColor Cyan
Write-Host "  Status: .\status.ps1" -ForegroundColor Cyan
Write-Host "  Recompile: .\plsql-only.ps1" -ForegroundColor Cyan

