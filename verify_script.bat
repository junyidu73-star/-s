@echo off
REM 验证脚本语法

echo 验证 RUN_CLEAN.cmd 语法...

REM 简单的语法检查
findstr /R "^@echo" RUN_CLEAN.cmd >nul
if %errorlevel% equ 0 (
    echo ✓ 脚本格式正确
) else (
    echo ✗ 脚本格式有问题
    exit /b 1
)

REM 检查关键行
findstr "venv\Scripts\activate.bat" RUN_CLEAN.cmd >nul
if %errorlevel% equ 0 (
    echo ✓ 虚拟环境激活命令存在
) else (
    echo ✗ 缺少虚拟环境激活命令
    exit /b 1
)

findstr "python -m uvicorn" RUN_CLEAN.cmd >nul
if %errorlevel% equ 0 (
    echo ✓ 后端启动命令存在
) else (
    echo ✗ 缺少后端启动命令
    exit /b 1
)

findstr "npm run dev" RUN_CLEAN.cmd >nul
if %errorlevel% equ 0 (
    echo ✓ 前端启动命令存在
) else (
    echo ✗ 缺少前端启动命令
    exit /b 1
)

echo.
echo ✓ 脚本验证完成 - 所有检查通过
echo.
pause
