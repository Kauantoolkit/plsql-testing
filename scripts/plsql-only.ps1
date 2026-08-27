# Script PowerShell: COMPILAR APENAS PLSQL PACKAGES
# Conversão de compile_order.bat → PowerShell limpo

param([switch]$Clean = $false)

# Config
$oracleHome = 'D:\banco_oracle\dbhomeXE'
$usuario = 'system'
$senha = 'root'
$banco = 'xe'
$sqlplus = "$oracleHome\bin\sqlplus.exe"

if (-not (Test-Path $sqlplus)) {
    Write-Host "❌ SQL*Plus não encontrado!" -ForegroundColor Red
    exit 1
}

Write-Host "🔧 Compilando PLSQL..." -ForegroundColor Cyan

if ($Clean) {
    Write-Host "🧹 Limpando packages inválidos..." -ForegroundColor Yellow
    & $sqlplus -s "$usuario/$senha@$banco" "@clean-packages.sql"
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
    Write-Host "  📦 $pkg"
    $result = & $sqlplus -s "$usuario/$senha@$banco" "@$path" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "    ✅ OK" -ForegroundColor Green
    } else {
        Write-Host "    ❌ FALHA" -ForegroundColor Red
    }
}

Write-Host "`n✅ PLSQL compilado! Use -Clean para limpar antes." -ForegroundColor Green

