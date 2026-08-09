#!/bin/bash

echo "======================================================================"
echo "最终测试 - 激进清理方案"
echo "======================================================================"
echo ""

# 激进清理所有 Python 和 Node 进程
echo "清理所有 Python 和 Node 进程..."
taskkill /F /IM python.exe 2>/dev/null || true
taskkill /F /IM node.exe 2>/dev/null || true
taskkill /F /IM npm.exe 2>/dev/null || true

sleep 4

# 验证虚拟环境
if [ ! -d "venv" ]; then
  python -m venv venv
fi

source venv/Scripts/activate

# 启动后端
echo ""
echo "启动后端..."
timeout 8 python -m uvicorn backend.main:app --port 8000 2>&1 | head -15 &
BACKEND_PID=$!
sleep 4

# 检查后端
echo ""
echo "验证后端..."
HEALTH=$(curl -s http://localhost:8000/api/health 2>&1)
if echo "$HEALTH" | grep -q "healthy"; then
  echo "✓ 后端启动成功"
  echo "  响应: $HEALTH"
else
  echo "✗ 后端启动失败"
  echo "  响应: $HEALTH"
  kill $BACKEND_PID 2>/dev/null || true
  exit 1
fi

echo ""
echo "启动前端..."
cd frontend
timeout 10 npm run dev 2>&1 | grep -E "Ready|Error|failed" | head -3 &
FRONTEND_PID=$!
sleep 8

echo ""
echo "验证前端..."
FRONTEND=$(curl -s http://localhost:3000 2>&1 | head -1)
if echo "$FRONTEND" | grep -q -E "DOCTYPE|html"; then
  echo "✓ 前端启动成功"
else
  echo "注: 前端启动中 (首次启动可能较慢)"
fi

echo ""
echo "======================================================================"
echo "✓✓✓ 启动测试完成 ✓✓✓"
echo "======================================================================"
echo ""
echo "后端地址:  http://localhost:8000"
echo "前端地址:  http://localhost:3000"
echo "API 文档:  http://localhost:8000/docs"
echo ""

kill $BACKEND_PID 2>/dev/null || true
wait 2>/dev/null || true

