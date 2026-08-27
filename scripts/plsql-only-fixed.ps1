# Script PowerShell: COMPILAR APENAS PLSQL PACKAGES no Schema BIBLIOTECA
# ✅ FIX: Usa BIBLIOTECA ao invés de SYSTEM

param([switch]$Clean = $false)

# Config - Schema BIBLIOTECA
$oracleHome = Read-Host "Oracle Home (default D:\banco_oracle\dbhomeXE)"
if (-not $oracleHome) { $oracleHome = 'D:\banco_oracle\dbhomeXE' }

$bibliotecaUser = 'biblioteca'
$bibliotecaSenha = Read-Host "BIBLIOTECA senha (default root)"
if (-not $bibliotecaSenha) { $bibliotecaSenha = 'root' }

$banco = Read-Host "Oracle banco/PDB (default localhost:1521/XEPDB1)"
if (-not $banco) { $banco = 'localhost:1521/XEPDB1' }

$sqlplus = "$oracleHome\bin\sqlplus.exe"

Write-Host "`n🚨 Protegido: PLSQL APENAS em BIBLIOTECA schema!" -ForegroundColor Red

if (-not (Test-Path $sqlplus)) {
    Write-Host "❌ SQL*Plus não encontrado!" -ForegroundColor Red
    exit 1
}

Write-Host "🔧 Compilando PLSQL (Schema BIBLIOTECA)..." -ForegroundColor Cyan

if ($Clean) {
    Write-Host "🧹 Limpando packages (BIBLIOTECA)..." -ForegroundColor Yellow
    & $sqlplus -s "$bibliotecaUser/$bibliotecaSenha@$banco" "@clean-packages.sql"
}

$order = @(
    'pacote_autenticacao.sql',
    'pacote_autorizacao.sql', 
    'pacote_usuarios.sql',
    'pacote_autores.sql',
    'pacote_livros.sql',
    'pacote_emprestimos.sql',
    'funcoes_utilitarias.sql',
    'triggers_auditoria.sql'
)

foreach ($pkg in $order) {
    $path = "..\plsql_objects\$pkg"
    Write-Host "  📦 BIBLIOTECA.$pkg"
    & $sqlplus -s "$bibliotecaUser/$bibliotecaSenha@$banco" "@$path"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "🚨 ERRO compilando $pkg. Abortando!" -ForegroundColor Red
        exit 1
    }
    Write-Host "    ✅ OK" -ForegroundColor Green
}

Write-Host "`n✅ PLSQL compilado no schema BIBLIOTECA!" -ForegroundColor Green
Write-Host "Use: .\plsql-only-fixed.ps1 -Clean para limpar antes." -ForegroundColor Cyan

