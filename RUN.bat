@echo off
cd /d "%~dp0"
taskkill /F /IM python.exe 2>nul
taskkill /F /IM node.exe 2>nul
timeout /t 3 /nobreak
start "Backend" cmd /k "venv\Scripts\activate.bat && python -m uvicorn backend.main:app --port 8000"
timeout /t 4 /nobreak
start "Frontend" cmd /k "cd frontend && npm run dev"
