@echo off
REM PRISMA Deep Research Agent - Startup Script

setlocal enabledelayedexpansion

echo.
echo ¨X¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨[
echo ¨U   PRISMA Deep Research Agent - Application Startup             ¨U
echo ¨^¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨a
echo.

REM Check if venv exists
if not exist venv (
    echo Creating Python virtual environment...
    python -m venv venv
    if errorlevel 1 (
        echo Error: Failed to create virtual environment
        pause
        exit /b 1
    )
)

REM Activate venv
echo Activating Python environment...
call venv\Scripts\activate.bat

REM Check if dependencies are installed
echo Checking Python dependencies...
pip list 2>nul | findstr fastapi >nul
if errorlevel 1 (
    echo Installing Python dependencies (this may take a minute)...
    pip install -q -r requirements.txt
    if errorlevel 1 (
        echo Error: Failed to install Python dependencies
        pause
        exit /b 1
    )
)

REM Check frontend dependencies
echo Checking Node.js dependencies...
if not exist "frontend\node_modules" (
    echo Installing Node.js dependencies (this may take a minute)...
    cd frontend
    call npm install --legacy-peer-deps -q
    if errorlevel 1 (
        echo Error: Failed to install Node.js dependencies
        pause
        exit /b 1
    )
    cd ..
)

echo.
echo ¨X¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨[
echo ¨U          All dependencies installed successfully!               ¨U
echo ¨^¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨a
echo.

REM Copy environment file if not exists
if not exist .env (
    echo Creating .env file from template...
    copy .env.example .env >nul
    echo Note: Update .env with your API keys if needed
)

echo.
echo Starting PRISMA Deep Research Agent...
echo.

REM Create two separate startup options
color 0A
echo ¨X¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨[
echo ¨U                  Choose Startup Option                         ¨U
echo ¨U                                                                ¨U
echo ¨U  1. Run Backend Only (API at http://localhost:8000)           ¨U
echo ¨U  2. Run Frontend Only (UI at http://localhost:3000)           ¨U
echo ¨U  3. Run Both (Recommended - opens 2 windows)                  ¨U
echo ¨U  4. Exit                                                       ¨U
echo ¨U                                                                ¨U
echo ¨^¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨T¨a
echo.

set /p choice="Enter your choice (1-4): "

if "%choice%"=="1" (
    color 0B
    echo.
    echo Starting Backend (FastAPI)...
    echo.
    echo 