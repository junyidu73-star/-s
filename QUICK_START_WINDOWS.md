# 🚀 Quick Start - Windows

## 一键启动 (推荐)

在项目根目录打开命令行或 PowerShell，运行：

```bash
START_APP.bat
```

然后选择选项 **3** (同时启动后端和前端)

---

## 手动启动

### 方式 1: 两个终端分别启动

#### 终端 1 - 启动后端 (FastAPI)

```bash
cd D:\论文自动话程序界面
venv\Scripts\activate
python -m uvicorn backend.main:app --reload --port 8000
```

等待看到：
```
INFO:     Uvicorn running on http://127.0.0.1:8000
```

#### 终端 2 - 启动前端 (Next.js)

```bash
cd D:\论文自动话程序界面\frontend
npm run dev
```

等待看到：
```
ready - started server on 0.0.0.0:3000
```

---

## 访问应用

| 服务 | 地址 | 说明 |
|------|------|------|
| **前端 UI** | http://localhost:3000 | 主界面 |
| **后端 API** | http://localhost:8000 | API 端点 |
| **API 文档** | http://localhost:8000/docs | Swagger UI |

---

## 测试应用

1. 打开 http://localhost:3000
2. 点击右上角 "API Settings"
3. 输入你的 API 密钥 (可选)
4. 输入研究主题，点击 "Start Research"
5. 观察实时日志
6. 下载结果 (ZIP 文件)

---

## 常见问题

### ❌ "ModuleNotFoundError: No module named 'fastapi'"

```bash
venv\Scripts\activate
pip install -r requirements.txt
```

### ❌ "npm: command not found"

安装 Node.js: https://nodejs.org/ (选择 LTS 版本)

### ❌ 端口被占用 (8000 or 3000)

查看占用的进程：
```bash
netstat -ano | findstr :8000
netstat -ano | findstr :3000
```

然后在任务管理器中关闭该进程，或使用其他端口：
```bash
python -m uvicorn backend.main:app --reload --port 8001
cd frontend && npm run dev -- -p 3001
```

### ❌ 前端无法连接后端

1. 确保后端在 http://localhost:8000 运行
2. 打开浏览器 F12 查看控制台错误
3. 检查 CORS 设置 (通常自动配置)

---

## 下一步

- 📖 查看完整指南: README.md
- 🚀 部署到云端: DEPLOYMENT.md
- 🔌 API 文档: API.md

**现在就开始吧！** 🎉
