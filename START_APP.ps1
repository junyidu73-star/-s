# PRISMA Deep Research Agent - PowerShell 启动脚本

Write-Host "================================" -ForegroundColor Green
Write-Host "PRISMA 应用启动" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""

# 检查虚拟环境
if (-not (Test-Path "venv")) {
    Write-Host "创建虚拟环境..."
    python -m venv venv
}

# 激活虚拟环境
Write-Host "激活 Python 虚拟环境..."
& ".\venv\Scripts\Activate.ps1"

# 检查并安装 Python 依赖
Write-Host "检查 Python 依赖..."
$fastapi = pip list | Select-String "fastapi"
if (-not $fastapi) {
    Write-Host "安装 Python 依赖..."
    pip install -q -r requirements.txt
}

# 检查并安装 Node 依赖
Write-Host "检查 Node.js 依赖..."
if (-not (Test-Path "frontend\node_modules")) {
    Write-Host "安装 Node.js 依赖..."
    cd frontend
    npm install --legacy-peer-deps -q
    cd ..
}

Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "启动后端和前端..." -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""

# 启动后端
Write-Host "启动后端 (FastAPI on port 8000)..."
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; `& '.\venv\Scripts\Activate.ps1'; python -m uvicorn backend.main:app --reload --port 8000" -WindowStyle Normal

# 等待后端启动
Start-Sleep -Seconds 3

# 启动前端
Write-Host "启动前端 (Next.js on port 3000)..."
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD\frontend'; npm run dev" -WindowStyle Normal

Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "✓ 两个服务已启动！" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""
Write-Host "前端 UI:      http://localhost:3000" -ForegroundColor Cyan
Write-Host "后端 API:     http://localhost:8000" -ForegroundColor Cyan
Write-Host "API 文档:     http://localhost:8000/docs" -ForegroundColor Cyan
Write-Host ""
Write-Host "请在浏览器中打开 http://localhost:3000" -ForegroundColor Yellow
Write-Host ""
