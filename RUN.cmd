@echo off
REM PRISMA Deep Research Agent - Windows 启动脚本

setlocal enabledelayedexpansion

echo.
echo ====================================================================
echo   PRISMA Deep Research Agent - 应用启动
echo ====================================================================
echo.

REM 运行 PowerShell 脚本
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0START_APP.ps1"

pause
