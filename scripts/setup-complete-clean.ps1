# Clean ASCII setup script - no special chars causing parse errors
$oracleHome = Read-Host "Oracle Home (default D:\banco_oracle\dbhomeXE)"
if (-not $oracleHome) { $oracleHome = 'D:\banco_oracle\dbhomeXE' }

$systemUser = 'system'
$systemSenha = Read-Host "SYSTEM senha (default root)" 
if (-not $systemSenha) { $systemSenha = 'root' }

$bibliotecaUser = 'biblioteca'
$bibliotecaSenha = Read-Host "BIBLIOTECA senha (default root)" 
if (-not $bibliotecaSenha) { $bibliotecaSenha = 'root' }

$banco = Read-Host "Oracle banco/SID/PDB (default localhost:1521/XEPDB1)"
if (-not $banco) { $banco = 'localhost:1521/XEPDB1' }

Write-Host "ATENCAO: Setup CRIA schema BIBLIOTECA. NUNCA rode SQL manual como SYS!" -ForegroundColor Red

$sqlplus = "$oracleHome\bin\sqlplus.exe"

if (-not (Test-Path $sqlplus)) {
    Write-Host "ERRO: SQL*Plus nao encontrado: $sqlplus" -ForegroundColor Red
    exit 1
}

Write-Host "=======================================" 
Write-Host "SETUP COMPLETO - BIBLIOTECA"
Write-Host "======================================="

Write-Host "[0/6] Pre-validacao SYS limpo..."
powershell.exe -ExecutionPolicy Bypass -File .\validate-schema-clean.ps1
if ($LASTEXITCODE -ne 0) { 
    Write-Host "SYS contaminado! Limpe primeiro." -ForegroundColor Red
    exit 1 
}

Write-Host "[1/6] Criando schema BIBLIOTECA (apenas SYSTEM)..."
$schemaScript = '..\banco_dados\00_criar_schema_biblioteca.sql'
& $sqlplus "$systemUser/$systemSenha@$banco" "@$schemaScript"

Write-Host "[2/6] Criando tabelas..."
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
    Write-Host "Executando $script"
    & $sqlplus "$bibliotecaUser/$bibliotecaSenha@$banco" "@$script"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERRO em $script. Abortando!" -ForegroundColor Red
        exit 1
    }
}

Write-Host "[3/6] Compilando packages..."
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
    Write-Host "Compilando $script"
    & $sqlplus "$bibliotecaUser/$bibliotecaSenha@$banco" "@$script"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERRO compilando $script. Abortando!" -ForegroundColor Red
        exit 1
    }
}

Write-Host "[4/6] Verificando erros..."
& $sqlplus "$bibliotecaUser/$bibliotecaSenha@$banco" "@..\mostrar_erros.sql"

Write-Host "[5/6] Testando autenticacao..."
& $sqlplus "$bibliotecaUser/$bibliotecaSenha@$banco" "@test-auth.sql"

Write-Host "[6/6] Validacao FINAL - SEM objetos no SYS..."
powershell.exe -ExecutionPolicy Bypass -File .\validate-schema-clean.ps1
if ($LASTEXITCODE -eq 0) {
    Write-Host "SETUP COMPLETO CONCLUIDO! Schema BIBLIOTECA protegido." -ForegroundColor Green
} else {
    Write-Host "FALHA: SYS ainda contaminado!" -ForegroundColor Red
}
Write-Host "======================================="
