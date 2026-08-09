#!/bin/bash

echo "======================================================================"
echo "测试修复后的 RUN_CLEAN.cmd 功能"
echo "======================================================================"
echo ""

# 彻底清理所有进程
echo "清理所有占用的端口..."
python << PYTHONEOF
import subprocess
import time

for port in [8000, 3000]:
    try:
        result = subprocess.run(['netstat', '-ano'], capture_output=True, text=True)
        for line in result.stdout.split('\n'):
            if f':{port}' in line and 'LISTENING' in line:
                parts = line.split()
                pid = parts[-1]
                try:
                    subprocess.run(['taskkill', '/PID', pid, '/F', '/T'],
                                 stdout=subprocess.DEVNULL,
                                 stderr=subprocess.DEVNULL)
                    print(f'已清理端口 {port} (PID: {pid})')
                except:
                    pass
    except:
        pass

time.sleep(2)
PYTHONEOF

sleep 3

# 验证虚拟环境
if [ ! -d "venv" ]; then
  python -m venv venv
fi

source venv/Scripts/activate

# 启动后端测试
echo ""
echo "启动后端 (应该无错误)..."
timeout 8 python -m uvicorn backend.main:app --port 8000 2>&1 | head -12 &
BACKEND_PID=$!
sleep 4

echo ""
echo "检查后端健康状态..."
HEALTH=$(curl -s http://localhost:8000/api/health 2>&1)
if echo "$HEALTH" | grep -q "healthy"; then
  echo "✓ 后端正常"
else
  echo "✗ 后端异常: $HEALTH"
fi

echo ""
echo "启动前端..."
cd frontend
timeout 10 npm run dev 2>&1 | grep "Ready" &
sleep 8

echo "✓ 测试完成"

kill $BACKEND_PID 2>/dev/null || true

