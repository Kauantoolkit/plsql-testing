# Script PowerShell para executar todos os scripts SQL do projeto Biblioteca
# Ajuste as variáveis abaixo conforme sua configuração

# Configuração do banco de dados
$oracleHome = "D:\banco_oracle\dbhomeXE"
$usuario = "system"
$senha = "root"
$banco = "xe"

$sqlplus = "$oracleHome\bin\sqlplus.exe"

# Verifica se o SQL*Plus existe
if (-not (Test-Path $sqlplus)) {
    Write-Host "Erro: SQL*Plus não encontrado em $sqlplus" -ForegroundColor Red
    Write-Host "Por favor, ajuste o caminho do Oracle Home no script" -ForegroundColor Yellow
    exit 1
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Executando scripts do Banco de Dados" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Scripts do banco de dados
$scripts = @(
    "banco_dados\01_criar_tabelas.sql",
    "banco_dados\02_sequencias.sql",
    "banco_dados\03_constraints.sql",
    "banco_dados\04_inserir_dados_teste.sql",
    "plsql_objects\pacote_autores.sql",
    "plsql_objects\pacote_livros.sql",
    "plsql_objects\pacote_emprestimos.sql",
    "plsql_objects\funcoes_utilitarias.sql",
    "plsql_objects\triggers_auditoria.sql"
)

# Executa cada script
foreach ($script in $scripts) {
    Write-Host "Executando: $script" -ForegroundColor Yellow
    & $sqlplus "$usuario/$senha@$banco" "@$script"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "OK: $script executado com sucesso" -ForegroundColor Green
    } else {
        Write-Host "Erro ao executar: $script" -ForegroundColor Red
    }
    Write-Host "-----------------------------------" -ForegroundColor Gray
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Execução concluída!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

