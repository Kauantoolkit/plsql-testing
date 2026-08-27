# Script PowerShell: START FRONTEND + API
# Navega para frontend/ e roda npm

Write-Host "🌐 Iniciando Frontend + API..." -ForegroundColor Cyan

# cd frontend
Set-Location frontend

# npm install se necessário  
if (-not (Test-Path node_modules)) {
    Write-Host "📦 Instalando dependências..." -ForegroundColor Yellow
    npm install
}

# Start dev server
Write-Host "🚀 Iniciando servidor: http://localhost:3000" -ForegroundColor Green
npm run dev

# Mantenha rodando (nodemon auto-reload)

