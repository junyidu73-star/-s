@echo off
REM PRISMA Deep Research Agent - 启动脚本 (稳定版)

setlocal enabledelayedexpansion

echo.
echo ====================================================================
echo   PRISMA Deep Research Agent - 应用启动
echo ====================================================================
echo.

REM 获取脚本所在目录
cd /d "%~dp0"

REM 清理所有 Python 和 Node 进程
echo 清理残留进程...
taskkill /F /IM python.exe 2>nul
taskkill /F /IM node.exe 2>nul
taskkill /F /IM npm.exe 2>nul

timeout /t 2 /nobreak

REM 检查虚拟环境
if not exist venv (
    echo 创建虚拟环境...
    python -m venv venv
    if errorlevel 1 (
        echo 错误: 无法创建虚拟环境
        echo 请确保已安装 Python
        pause
        exit /b 1
    )
)

REM 检查 Python 依赖
echo 检查 Python 依赖...
call venv\Scripts\activate.bat
if errorlevel 1 (
    echo 错误: 无法激活虚拟环境
    pause
    exit /b 1
)

pip list 2>nul | findstr fastapi >nul
if errorlevel 1 (
    echo 安装 Python 依赖...
    pip install -q -r requirements.txt
    if errorlevel 1 (
        echo 错误: 无法安装 Python 依赖
        pause
        exit /b 1
    )
)

REM 检查 Node 依赖
echo 检查 Node.js 依赖...
if not exist "frontend\node_modules" (
    echo 安装 Node.js 依赖...
    cd frontend
    call npm install --legacy-peer-deps -q
    if errorlevel 1 (
        echo 错误: 无法安装 Node.js 依赖
        cd ..
        pause
        exit /b 1
    )
    cd ..
)

echo.
echo ====================================================================
echo   启动后端和前端...
echo ====================================================================
echo.

REM 启动后端
echo 启动后端 (FastAPI)...
start "PRISMA Backend" cmd /k "cd /d %cd% && call venv\Scripts\activate.bat && python -m uvicorn backend.main:app --port 8000"

REM 等待后端启动
timeout /t 4 /nobreak

REM 启动前端
echo 启动前端 (Next.js)...
start "PRISMA Frontend" cmd /k "cd /d %cd%\frontend && call npm run dev"

echo.
echo ====================================================================
echo   ✓ 两个服务已启动！
echo ====================================================================
echo.
echo 后端地址:   http://localhost:8000
echo 前端地址:   http://localhost:3000
echo API 文档:   http://localhost:8000/docs
echo.
echo 请在浏览器中打开: http://localhost:3000
echo.
echo 关闭此窗口将停止启动脚本 (服务会继续运行)
echo.

pause
