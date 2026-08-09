#!/bin/bash

# 模拟 RUN_CLEAN.cmd 的功能

echo "清理端口..."
lsof -i :8000 2>/dev/null | awk 'NR>1 {print $2}' | xargs kill -9 2>/dev/null || true
lsof -i :3000 2>/dev/null | awk 'NR>1 {print $2}' | xargs kill -9 2>/dev/null || true
sleep 2

echo "验证虚拟环境..."
if [ ! -d "venv" ]; then
  echo "创建虚拟环境..."
  python -m venv venv
fi

echo "激活虚拟环境..."
source venv/Scripts/activate

echo "检查 Python 依赖..."
pip list | grep fastapi > /dev/null || pip install -q -r requirements.txt

echo "检查 Node 依赖..."
if [ ! -d "frontend/node_modules" ]; then
  echo "安装 Node 依赖..."
  cd frontend
  npm install --legacy-peer-deps -q
  cd ..
fi

echo ""
echo "======================================================================"
echo "启动测试..."
echo "======================================================================"
echo ""

# 启动后端
echo "启动后端..."
timeout 6 python -m uvicorn backend.main:app --port 8000 2>&1 | head -15 &
BACKEND_PID=$!
sleep 3

# 检查后端
echo "检查后端健康状态..."
HEALTH=$(curl -s http://localhost:8000/api/health 2>&1)
if echo "$HEALTH" | grep -q "healthy"; then
  echo "✓ 后端正常: $HEALTH"
else
  echo "✗ 后端失败: $HEALTH"
fi

echo ""

# 启动前端
echo "启动前端..."
cd frontend
timeout 10 npm run dev 2>&1 | grep -E "Ready|Error" &
FRONTEND_PID=$!
sleep 8

# 检查前端
echo "检查前端..."
FRONTEND_STATUS=$(curl -s http://localhost:3000 2>&1 | head -5)
if echo "$FRONTEND_STATUS" | grep -q -E "DOCTYPE|html"; then
  echo "✓ 前端正常"
else
  echo "✗ 前端失败"
fi

echo ""
echo "======================================================================"
echo "✓ 启动测试完成"
echo "======================================================================"

kill $BACKEND_PID 2>/dev/null || true
wait 2>/dev/null || true

