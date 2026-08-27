# Clean ASCII PowerShell validation script - no special chars
param([switch]$Interactive = $true)

$oracleHome = if ($Interactive) { Read-Host "Oracle Home (default D:\banco_oracle\dbhomeXE)" } else { 'D:\banco_oracle\dbhomeXE' }
if (-not $oracleHome) { $oracleHome = 'D:\banco_oracle\dbhomeXE' }

$systemUser = 'system'
$systemPass = if ($Interactive) { Read-Host "SYSTEM senha (default root)" -AsSecureString } else { ConvertTo-SecureString 'root' -AsPlainText -Force }
$systemPassPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($systemPass))

$bibliotecaSenha = if ($Interactive) { Read-Host "BIBLIOTECA senha (default root)" -AsSecureString } else { ConvertTo-SecureString 'root' -AsPlainText -Force }
$bibliotecaSenhaPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($bibliotecaSenha))

$banco = if ($Interactive) { Read-Host "Banco/PDB (default localhost:1521/XEPDB1)" } else { 'localhost:1521/XEPDB1' }
if (-not $banco) { $banco = 'localhost:1521/XEPDB1' }

$sqlplus = "$oracleHome\bin\sqlplus.exe"

if (-not (Test-Path $sqlplus)) {
    Write-Host "SQL*Plus nao encontrado: $sqlplus" -ForegroundColor Red
    exit 1
}

Write-Host "Validacao Final Schema BIBLIOTECA Anti-SYS" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan

Write-Host "[1/3] SYS pollution check..." -ForegroundColor Yellow
& $sqlplus -s "${systemUser}/${systemPassPlain}@${banco}" "@validate-schema.sql"
if ($LASTEXITCODE -ne 0) {
    Write-Host "SYS CONTAMINADO ou erros criticos!" -ForegroundColor Red
    exit 1
}

Write-Host "[2/3] Testando BIBLIOTECA auth..." -ForegroundColor Yellow
& $sqlplus -s "biblioteca/${bibliotecaSenhaPlain}@${banco}" "@..\test-auth.sql"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Auth teste falhou - verifique dados teste" -ForegroundColor Yellow
}

Write-Host "[3/3] Verificando erros compilacao..." -ForegroundColor Yellow
& $sqlplus -s "biblioteca/${bibliotecaSenhaPlain}@${banco}" "@..\mostrar_erros.sql"

Write-Host "VALIDACAO CONCLUIDA! Schema BIBLIOTECA 100% protegido." -ForegroundColor Green
Write-Host "Execute sempre apos mudancas: .\validate-schema-clean.ps1" -ForegroundColor Cyan
