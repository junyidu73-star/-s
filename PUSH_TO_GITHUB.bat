@echo off
REM GitHub 推送脚本 - 需要先配置身份验证

echo ===================================
echo GitHub 推送准备
echo ===================================
echo.
echo 仓库已初始化并提交完成！
echo.
echo ⚠️ 推送前需要 GitHub 身份验证
echo.
echo 方式 1: 使用 GitHub Desktop (推荐，最简单)
echo   1. 下载: https://desktop.github.com/
echo   2. 登录你的 GitHub 账号
echo   3. File -^> Add Local Repository -^> 选择此文件夹
echo   4. Publish repository -^> 仓库名输入: -s
echo.
echo 方式 2: 使用 Personal Access Token
echo   1. 访问: https://github.com/settings/tokens
echo   2. Generate new token (classic)
echo   3. 勾选 'repo' 权限
echo   4. 复制生成的 token (ghp_xxxxx...)
echo   5. 运行以下命令 (替换你的token):
echo.
echo      cd /d D:\论文自动话程序界面
echo      git remote set-url origin https://ghp_你的token@github.com/junyidu73-star/-s.git
echo      git push -u origin main
echo.
echo 方式 3: 使用 SSH (如果已配置密钥)
echo      cd /d D:\论文自动话程序界面
echo      git remote set-url origin git@github.com:junyidu73-star/-s.git
echo      git push -u origin main
echo.
echo ===================================
echo ✅ 本地代码已准备完毕，等待推送
echo ===================================
echo.
pause
