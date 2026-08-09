@echo off
REM PRISMA Deep Research Agent - Quick Start Script (Windows)
REM Run this to set up and start the application

setlocal enabledelayedexpansion

echo.
echo ╔════════════════════════════════════════════════╗
echo ║  PRISMA Deep Research Agent - Quick Start      ║
echo ║                  (Windows)                     ║
echo ╚════════════════════════════════════════════════╝
echo.

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Python not found. Please install Python 3.11+
    pause
    exit /b 1
)

for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
echo ✓ Python %PYTHON_VERSION%

REM Check Node.js
node --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Node.js not found. Please install Node.js 18+
    pause
    exit /b 1
)

for /f %%i in ('node --version') do set NODE_VERSION=%%i
echo ✓ Node.js %NODE_VERSION%

REM Create virtual environment
if not exist venv (
    echo.
    echo → Creating Python virtual environment...
    python -m venv venv
)

REM Activate virtual environment
echo → Activating virtual environment...
call venv\Scripts\activate.bat

REM Install Python dependencies
echo → Installing Python dependencies...
python -m pip install --upgrade pip setuptools wheel >nul 2>&1
pip install -r requirements.txt >nul 2>&1
echo ✓ Python dependencies installed

REM Install frontend dependencies
echo → Installing Node.js dependencies...
cd frontend
call npm install --silent >nul 2>&1
cd ..
echo ✓ Node.js dependencies installed

REM Create directories
if not exist backend\tests mkdir backend\tests
if not exist outputs mkdir outputs
if not exist data mkdir data
if not exist logs mkdir logs

REM Copy environment file
if not exist .env (
    copy .env.example .env
    echo ✓ Created .env file (update with your settings)
)

echo.
echo ╔════════════════════════════════════════════════╗
echo ║          Setup Complete!                       ║
echo ╚════════════════════════════════════════════════╝
echo.
echo Start development servers:
echo.
echo Command 1 (Backend):
echo   venv\Scripts\activate.bat
echo   python -m uvicorn backend.main:app --reload
echo.
echo Command 2 (Frontend - new terminal):
echo   cd frontend
echo   npm run dev
echo.
echo Access: http://localhost:3000
echo.
echo Or use Docker:
echo   docker-compose up -d
echo.
pause
