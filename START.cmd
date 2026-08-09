@echo off
REM PRISMA Deep Research Agent - 一键启动

cd /d "%~dp0"

REM 清理进程
taskkill /F /IM python.exe 2>nul
taskkill /F /IM node.exe 2>nul
timeout /t 2 /nobreak

REM 激活虚拟环境并启动后端
start "PRISMA Backend" cmd /k "cd /d %cd% && call venv\Scripts\activate.bat && python -m uvicorn backend.main:app --port 8000"

REM 等待后端启动
timeout /t 3 /nobreak

REM 启动前端
start "PRISMA Frontend" cmd /k "cd /d %cd%\frontend && npm run dev"

echo.
echo 应用已启动！
echo 后端: http://localhost:8000
echo 前端: http://localhost:3000
echo.
