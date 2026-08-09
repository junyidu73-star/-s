@echo off
REM PRISMA Deep Research Agent - Simple Startup Script
REM 为了避免路径编码问题，使用当前目录变量

setlocal enabledelayedexpansion

echo.
echo ====================================================================
echo   PRISMA Deep Research Agent - 应用启动
echo ====================================================================
echo.

REM Check if venv exists
if not exist venv (
    echo 创建 Python 虚拟环境...
    python -m venv venv
    if errorlevel 1 (
        echo 错误：无法创建虚拟环境
        pause
        exit /b 1
    )
)

REM Activate venv
echo 激活 Python 环境...
call venv\Scripts\activate.bat

REM Check if dependencies are installed
echo 检查 Python 依赖...
pip list 2>nul | findstr fastapi >nul
if errorlevel 1 (
    echo 安装 Python 依赖 (可能需要 1 分钟)...
    pip install -q -r requirements.txt
    if errorlevel 1 (
        echo 错误：无法安装 Python 依赖
        pause
        exit /b 1
    )
)

REM Check frontend dependencies
echo 检查 Node.js 依赖...
if not exist "frontend\node_modules" (
    echo 安装 Node.js 依赖 (可能需要 1 分钟)...
    cd frontend
    call npm install --legacy-peer-deps -q
    if errorlevel 1 (
        echo 错误：无法安装 Node.js 依赖
        pause
        exit /b 1
    )
    cd ..
)

echo.
echo ====================================================================
echo   所有依赖安装成功！
echo ====================================================================
echo.

REM Copy environment file if not exists
if not exist .env (
    echo 从模板创建 .env 文件...
    copy .env.example .env >nul
    echo 注意：如需要可在 .env 中更新 API 密钥
)

echo.
echo 启动 PRISMA Deep Research Agent...
echo.

REM Start backend in new window
echo 启动后端 (FastAPI)...
start "PRISMA Backend" cmd /k "cd /d %cd% && venv\Scripts\activate && python -m uvicorn backend.main:app --reload --port 8000"

REM Wait for backend to start
timeout /t 3 /nobreak

REM Start frontend in new window
echo 启动前端 (Next.js)...
start "PRISMA Frontend" cmd /k "cd /d %cd%\frontend && npm run dev"

REM Wait a bit
timeout /t 2 /nobreak

echo.
echo ====================================================================
echo   ✓ 两个服务已启动！
echo ====================================================================
echo.
echo   前端 UI:     http://localhost:3000
echo   后端 API:    http://localhost:8000
echo   API 文档:    http://localhost:8000/docs
echo.
echo   请在浏览器中打开 http://localhost:3000
echo.
pause
