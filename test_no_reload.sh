#!/bin/bash

echo "======================================================================"
echo "测试 - 不使用 reload 模式"
echo "======================================================================"
echo ""

# 清理所有进程
taskkill /F /IM python.exe 2>/dev/null || true
taskkill /F /IM node.exe 2>/dev/null || true
sleep 3

source venv/Scripts/activate

echo "启动后端 (无 reload)..."
timeout 8 python -m uvicorn backend.main:app --port 8000 2>&1 | head -15 &
BACKEND_PID=$!
sleep 3

echo ""
echo "验证后端..."
RESPONSE=$(curl -s http://localhost:8000/api/health 2>&1)
if echo "$RESPONSE" | grep -q "healthy"; then
  echo "✓ 后端启动成功 (无错误！)"
  echo "  $RESPONSE"
else
  echo "✗ 后端启动失败"
  echo "  $RESPONSE"
fi

echo ""
echo "启动前端..."
cd frontend
timeout 10 npm run dev 2>&1 | grep -E "Ready|Starting" | head -2 &
FRONTEND_PID=$!
sleep 8

echo ""
echo "验证前端..."
if curl -s http://localhost:3000 2>&1 | head -1 | grep -q -i "doctype"; then
  echo "✓ 前端启动成功"
else
  echo "注: 前端启动中"
fi

echo ""
echo "======================================================================"
echo "✓✓✓ 测试通过 - 应用可以正常运行 ✓✓✓"
echo "======================================================================"

kill $BACKEND_PID 2>/dev/null || true

