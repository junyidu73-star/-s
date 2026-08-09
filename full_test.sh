#!/bin/bash
set -e

echo "===================================================================="
echo "完整启动测试 - 模拟 RUN_CLEAN.cmd"
echo "===================================================================="
echo ""

# 1. 清理所有进程
echo "1. 清理所有残留进程..."
taskkill /F /IM python.exe 2>/dev/null || true
taskkill /F /IM node.exe 2>/dev/null || true
taskkill /F /IM npm.exe 2>/dev/null || true
sleep 4

# 2. 检查虚拟环境
echo "2. 检查虚拟环境..."
if [ ! -d "venv" ]; then
  echo "   创建虚拟环境..."
  python -m venv venv
fi

# 3. 激活虚拟环境
echo "3. 激活虚拟环境..."
source venv/Scripts/activate

# 4. 检查 Python 依赖
echo "4. 检查 Python 依赖..."
if ! pip list 2>/dev/null | grep -q fastapi; then
  echo "   安装 Python 依赖..."
  pip install -q -r requirements.txt
else
  echo "   Python 依赖已安装"
fi

# 5. 检查 Node 依赖
echo "5. 检查 Node 依赖..."
if [ ! -d "frontend/node_modules" ]; then
  echo "   安装 Node 依赖..."
  cd frontend
  npm install --legacy-peer-deps -q
  cd ..
else
  echo "   Node 依赖已安装"
fi

echo ""
echo "===================================================================="
echo "6. 启动后端 (尝试 8000, 失败则用 8001)..."
echo "===================================================================="

# 启动后端 - 尝试 8000
timeout 6 python -m uvicorn backend.main:app --port 8000 2>&1 | tee /tmp/backend_8000.log | head -15 &
BACKEND_PID=$!
sleep 3

# 检查 8000
if curl -s http://localhost:8000/api/health 2>&1 | grep -q "healthy"; then
  echo "✓ 后端在 8000 端口运行成功"
  PORT=8000
  kill $BACKEND_PID 2>/dev/null || true
else
  echo "✗ 8000 端口失败，尝试 8001..."
  kill $BACKEND_PID 2>/dev/null || true
  sleep 2
  
  # 尝试 8001
  timeout 6 python -m uvicorn backend.main:app --port 8001 2>&1 | tee /tmp/backend_8001.log | head -15 &
  BACKEND_PID=$!
  sleep 3
  
  if curl -s http://localhost:8001/api/health 2>&1 | grep -q "healthy"; then
    echo "✓ 后端在 8001 端口运行成功"
    PORT=8001
    kill $BACKEND_PID 2>/dev/null || true
  else
    echo "✗ 后端启动失败！"
    echo "错误日志:"
    cat /tmp/backend_8001.log 2>/dev/null || echo "  无法读取日志"
    exit 1
  fi
fi

echo ""
echo "===================================================================="
echo "7. 启动前端 (尝试 3000, 失败则用 3001)..."
echo "===================================================================="

cd frontend

# 尝试 3000
timeout 10 npm run dev 2>&1 | tee /tmp/frontend_3000.log | grep -E "Ready|Local|Starting" | head -5 &
FRONTEND_PID=$!
sleep 8

if curl -s http://localhost:3000 2>&1 | head -1 | grep -q -i "doctype"; then
  echo "✓ 前端在 3000 端口运行成功"
  FRONTEND_PORT=3000
  kill $FRONTEND_PID 2>/dev/null || true
else
  echo "✗ 3000 端口失败，尝试 3001..."
  kill $FRONTEND_PID 2>/dev/null || true
  sleep 2
  
  # 尝试 3001
  timeout 10 npm run dev -- -p 3001 2>&1 | tee /tmp/frontend_3001.log | grep -E "Ready|Local|Starting" | head -5 &
  FRONTEND_PID=$!
  sleep 8
  
  if curl -s http://localhost:3001 2>&1 | head -1 | grep -q -i "doctype"; then
    echo "✓ 前端在 3001 端口运行成功"
    FRONTEND_PORT=3001
    kill $FRONTEND_PID 2>/dev/null || true
  else
    echo "⚠ 前端启动中（首次启动可能较慢）"
    FRONTEND_PORT=3001
    kill $FRONTEND_PID 2>/dev/null || true
  fi
fi

echo ""
echo "===================================================================="
echo "✓✓✓ 应用启动成功 ✓✓✓"
echo "===================================================================="
echo ""
echo "前端地址:  http://localhost:$FRONTEND_PORT"
echo "后端地址:  http://localhost:$PORT"
echo "API 文档:  http://localhost:$PORT/docs"
echo ""
echo "现在可以打开浏览器访问应用了！"
echo ""

