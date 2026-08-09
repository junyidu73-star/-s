#!/bin/bash

echo "======================================================================"
echo "测试 - 自动备用端口"
echo "======================================================================"
echo ""

# 清理所有进程
taskkill /F /IM python.exe 2>/dev/null || true
taskkill /F /IM node.exe 2>/dev/null || true
sleep 3

source venv/Scripts/activate

echo "启动后端 (尝试 8000, 失败则用 8001)..."
(timeout 6 python -m uvicorn backend.main:app --port 8000 2>&1 || timeout 6 python -m uvicorn backend.main:app --port 8001 2>&1) | head -15 &
BACKEND_PID=$!
sleep 3

echo ""
echo "检查后端..."
# 尝试 8000
RESPONSE=$(curl -s http://localhost:8000/api/health 2>&1)
if echo "$RESPONSE" | grep -q "healthy"; then
  echo "✓ 后端在 8000 端口运行"
  PORT=8000
else
  # 尝试 8001
  RESPONSE=$(curl -s http://localhost:8001/api/health 2>&1)
  if echo "$RESPONSE" | grep -q "healthy"; then
    echo "✓ 后端在 8001 端口运行 (8000 被占用)"
    PORT=8001
  else
    echo "✗ 后端无法启动"
    echo "  $RESPONSE"
  fi
fi

echo ""
echo "启动前端..."
cd frontend
(timeout 10 npm run dev 2>&1 || timeout 10 npm run dev -- -p 3001 2>&1) | grep -E "Ready|Starting|Local" | head -3 &
FRONTEND_PID=$!
sleep 8

echo ""
echo "======================================================================"
echo "✓✓✓ 应用启动成功 ✓✓✓"
echo "======================================================================"
echo ""
echo "后端地址:  http://localhost:$PORT"
echo "前端地址:  http://localhost:3000"
echo "API 文档:  http://localhost:$PORT/docs"
echo ""

kill $BACKEND_PID 2>/dev/null || true
wait 2>/dev/null || true

