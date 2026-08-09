# 🚀 立即运行 PRISMA Deep Research Agent

## Windows 用户 (推荐)

### 方式 1: 一键启动 (最简单)

```bash
START_APP.bat
```

然后选择选项:
- **选项 3**: 同时启动后端和前端 (推荐)

### 方式 2: 手动启动

#### 终端 1 - 启动后端 API

```bash
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
python -m uvicorn backend.main:app --reload --port 8000
```

等待看到:
```
Uvicorn running on http://127.0.0.1:8000
```

#### 终端 2 - 启动前端 UI

```bash
cd frontend
npm install
npm run dev
```

等待看到:
```
ready - started server on 0.0.0.0:3000
```

### 方式 3: Docker 启动 (最快)

```bash
docker-compose up -d
```

---

## macOS/Linux 用户

### 方式 1: 一键启动

```bash
chmod +x START_APP.sh
bash START_APP.sh
```

选择选项 3

### 方式 2: 手动启动

#### 终端 1 - 后端

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python -m uvicorn backend.main:app --reload --port 8000
```

#### 终端 2 - 前端

```bash
cd frontend
npm install
npm run dev
```

---

## 访问应用

| 服务 | 地址 | 用途 |
|------|------|------|
| **前端 UI** | http://localhost:3000 | 主界面，输入研究主题 |
| **后端 API** | http://localhost:8000 | API 端点 |
| **API 文档** | http://localhost:8000/docs | 交互式 API 文档 (Swagger) |
| **API 文档 2** | http://localhost:8000/redoc | API 文档 (ReDoc) |

---

## 测试应用

### 1. 打开前端 UI

访问 http://localhost:3000

### 2. 点击右上角 "API Settings"

### 3. 输入测试 API Key

**选项 A: 使用免费 API**
- OpenAI: 去 https://platform.openai.com，领取 $5 credit
- DeepSeek: 去 https://platform.deepseek.com，直接生成 key (免费)
- Tavily: 去 https://tavily.com，获取搜索 API key

**选项 B: 跳过 (仅使用免费数据源)**

### 4. 提交研究查询

- 主题: "Machine Learning"
- 学科: "Computer Science"
- 点击 "Start Research"

### 5. 观察实时日志

实时日志会显示:
- ✓ Searching OpenAlex...
- ✓ Found 50 papers
- ✓ Analysis complete
- ✓ Report generated

### 6. 下载结果

点击 "Download Results (ZIP)" 下载研究报告

---

## 常见问题

### ❌ "ModuleNotFoundError: No module named 'fastapi'"

**解决方案:**
```bash
source venv/Scripts/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

### ❌ "npm: command not found"

**解决方案:**
- 安装 Node.js: https://nodejs.org/ (选择 LTS 版本)
- 重启终端

### ❌ "Port 8000/3000 already in use"

**解决方案:**
```bash
# 找到占用端口的进程
lsof -i :8000  # 查看 8000 端口
lsof -i :3000  # 查看 3000 端口

# 杀死进程
kill -9 <PID>
```

### ❌ 前端无法连接后端

**检查:**
1. 后端是否在 http://localhost:8000 运行?
2. 浏览器控制台 (F12) 是否有错误?
3. 查看 CORS 设置 (通常自动配置)

### ❌ WebSocket 连接失败

**这是正常的** - 如果只运行前端而没有后端，WebSocket 会失败。
确保后端在运行!

---

## 依赖安装进度

首次运行时会自动安装:
- ✓ Python 包 (fastapi, uvicorn, pydantic 等)
- ✓ Node 包 (next, react, tailwindcss 等)

这可能需要 **2-5 分钟**，请耐心等待!

---

## 下一步

### 本地测试完成后

1. **创建 GitHub 仓库**
   ```bash
   chmod +x setup_github.sh  # 仅 Unix
   ./setup_github.sh
   ```

2. **部署到云端** (Render - 免费)
   - 访问 https://render.com
   - 用 GitHub 登录
   - 创建 Web Service
   - 连接此仓库
   - 使用 render.yaml 自动配置
   - 点击部署!

3. **分享给团队**
   - 应用链接: https://your-app.onrender.com
   - 文档: 查看项目中的 DEPLOYMENT.md

---

## 完整指南

- 📖 **README.md** - 项目概述
- 🚀 **DEPLOYMENT.md** - 云部署指南
- 🔌 **API.md** - API 文档
- ⚡ **QUICK_REFERENCE.md** - 命令速查表
- ✅ **INIT_CHECKLIST.md** - 完整检查清单

---

## 获取帮助

- **GitHub Issues**: 报告 bug
- **GitHub Discussions**: 提问
- **文档**: 查看 *.md 文件

---

**现在就开始吧! 🎉**

```bash
# 选择一个命令:

# Windows - 一键启动
START_APP.bat

# macOS/Linux - 一键启动
bash START_APP.sh

# 或手动启动 (见上面的"手动启动"部分)
```

**然后访问 http://localhost:3000 🚀**
