# Clean ASCII PowerShell validation script - DEFAULTS hardcoded non-interactive
$Interactive = $false
param([switch]$Interactive = $false)

$oracleHome = if ($Interactive) { Read-Host "Oracle Home (default D:\banco_oracle\dbhomeXE)" } else { 'D:\banco_oracle\dbhomeXE' }
if (-not $oracleHome) { $oracleHome = 'D:\banco_oracle\dbhomeXE' }

$systemUser = 'system'
$systemPass = if ($Interactive) { Read-Host "SYSTEM senha (default root)" -AsSecureString } else { ConvertTo-SecureString 'root' -AsPlainText -Force }
$systemPassPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($systemPass))

$bibliotecaSenha = if ($Interactive) { Read-Host "BIBLIOTECA senha (default root)" -AsSecureString } else { ConvertTo-SecureString 'root' -AsPlainText -Force }
$bibliotecaSenhaPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($bibliotecaSenha))

$banco = if ($Interactive) { Read-Host "Banco/PDB
