#!/bin/bash
# GitHub 推送脚本 | GitHub Push Script
# 运行此脚本将代码推送到 GitHub

set -e  # 遇到错误立即退出

echo "🚀 准备将代码推送到 GitHub..."
echo ""

# 检查是否已经是 git 仓库
if [ -d .git ]; then
    echo "✅ 检测到现有 git 仓库"
else
    echo "📦 初始化 git 仓库..."
    git init
    echo "✅ Git 仓库已初始化"
fi

echo ""
echo "📋 当前状态："
git status --short

echo ""
echo "📝 添加所有文件到暂存区..."
git add .

echo ""
echo "💾 创建提交..."
git commit -m "Ready for cloud deployment: Fixed pytest.ini, slimmed requirements.txt, added Chinese summary display, configured render.yaml and Dockerfile for production"

echo ""
echo "✅ 提交完成！"
echo ""
echo "⚠️  接下来需要你手动完成以下步骤："
echo ""
echo "1. 在 GitHub 创建一个新仓库（不要勾选 README、.gitignore、license）"
echo "   https://github.com/new"
echo ""
echo "2. 复制仓库 URL，然后运行（替换成你的实际 URL）："
echo "   git remote add origin https://github.com/你的用户名/你的仓库名.git"
echo ""
echo "3. 推送代码："
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "4. 部署到云端："
echo "   - 后端 → Render (https://render.com)"
echo "   - 前端 → Vercel (https://vercel.com)"
echo "   详细步骤见 DEPLOYMENT_GUIDE.md"
echo ""
echo "🎉 准备就绪！按照上述步骤完成推送和部署。"
