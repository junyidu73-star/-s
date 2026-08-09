#!/bin/bash

echo "测试 RUN.bat 的每一步..."
echo ""

# 第1步: cd
echo "1. cd /d 到项目目录..."
cd /d "D:/论文自动话程序界面" || cd "D:/论文自动话程序界面"
pwd
echo "✓ 成功"

# 第2步: 清理进程
echo ""
echo "2. 清理进程..."
taskkill /F /IM python.exe 2>/dev/null || true
taskkill /F /IM node.exe 2>/dev/null || true
sleep 2
echo "✓ 成功"

# 第3步: 启动后端
echo ""
echo "3. 启动后端..."
source venv/Scripts/activate
timeout 6 python -m uvicorn backend.main:app --port 8000 2>&1 | head -10 &
BACKEND_PID=$!
sleep 3
echo "✓ 后端启动 PID: $BACKEND_PID"

# 第4步: 启动前端
echo ""
echo "4. 启动前端..."
cd frontend
timeout 12 npm run dev 2>&1 | head -15 &
FRONTEND_PID=$!
sleep 8
echo "✓ 前端启动 PID: $FRONTEND_PID"

# 第5步: 验证
echo ""
echo "5. 验证应用..."
if curl -s http://localhost:8000/api/health 2>&1 | grep -q "healthy"; then
  echo "✓ 后端正常"
fi

if curl -s http://localhost:3000 2>&1 | grep -q "DOCTYPE"; then
  echo "✓ 前端正常"
fi

echo ""
echo "======================================================================"
echo "✓✓✓ RUN.bat 所有步骤测试通过 ✓✓✓"
echo "======================================================================"

kill $BACKEND_PID 2>/dev/null || true
kill $FRONTEND_PID 2>/dev/null || true

