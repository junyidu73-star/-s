# 云端部署指南 | Cloud Deployment Guide

本项目已配置为可快速部署到 **Render**、**Zeabur**、**Railway** 等云平台，后端可 24/7 运行，前端可部署到 Vercel。

---

## 📦 部署架构 | Deployment Architecture

推荐分离部署：
- **后端 (FastAPI)** → Render / Railway / Zeabur (免费套餐)
- **前端 (Next.js)** → Vercel / Netlify (免费套餐)

**为什么分离？**
- 后端需要持久进程处理 WebSocket 和文献检索
- 前端是静态站点，部署到 CDN 更快
- 免费套餐分开使用，不会耗尽单个平台额度

---

## 🚀 方案 1: 后端部署到 Render (推荐)

### 步骤 1: 推送代码到 GitHub

如果还没有 git 仓库，执行以下命令（在项目根目录）：

```bash
# 初始化 git 仓库
git init
git add .
git commit -m "Initial commit: PRISMA Research Agent ready for deployment"

# 推送到 GitHub（需要先在 GitHub 创建一个新仓库）
git remote add origin https://github.com/你的用户名/你的仓库名.git
git branch -M main
git push -u origin main
```

**重要提示：**
- `.env` 文件已被 `.gitignore` 保护，不会被推送（安全）
- `.env.example` 是模板，会被推送（正常）

### 步骤 2: 在 Render 部署后端

1. 访问 https://render.com 并登录（可用 GitHub 账号登录）
2. 点击 **"New +"** → **"Web Service"**
3. 连接你的 GitHub 仓库
4. Render 会自动检测到 `render.yaml`，配置如下：
   - **Name**: `prisma-research-agent-api`
   - **Runtime**: `Python 3`
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `uvicorn backend.main:app --host 0.0.0.0 --port $PORT`
   - **Plan**: `Free`

5. **环境变量**（在 Render 控制台设置）：
   ```
   PYTHONUNBUFFERED=1
   ENVIRONMENT=production
   LOG_LEVEL=info
   CORS_ORIGINS=["*"]
   ```

6. 点击 **"Create Web Service"**，Render 会自动构建和部署

7. 部署完成后，记下你的后端 URL（类似 `https://prisma-research-agent-api.onrender.com`）

**注意：**
- Render 免费套餐在无流量时会休眠（15 分钟无请求后），首次访问需等待 30-60 秒唤醒
- 每月有 750 小时免费额度（足够 24/7 运行）
- 文件系统是短暂的（ephemeral），但下载功能在同一请求周期内正常工作

### 步骤 3: 部署前端到 Vercel

1. 访问 https://vercel.com 并登录
2. 点击 **"Add New"** → **"Project"**
3. 导入你的 GitHub 仓库
4. 配置：
   - **Root Directory**: `frontend`
   - **Framework Preset**: `Next.js`
   - **Build Command**: `npm run build`
   - **Output Directory**: `.next`

5. **环境变量**（在 Vercel 设置）：
   ```
   NEXT_PUBLIC_API_URL=https://你的后端URL.onrender.com/api
   ```
   ⚠️ **关键**：把上面的 URL 替换成步骤 2 中 Render 给你的实际后端地址！

6. 点击 **"Deploy"**

7. 部署完成后，访问 Vercel 提供的 URL（如 `https://你的项目.vercel.app`）

---

## 🚀 方案 2: 全栈部署到 Railway

Railway 支持 Docker，可以把前后端打包到一个容器。

### 步骤 1: 推送代码到 GitHub（同上）

### 步骤 2: 在 Railway 部署

1. 访问 https://railway.app 并登录
2. 点击 **"New Project"** → **"Deploy from GitHub repo"**
3. 选择你的仓库
4. Railway 会自动检测 `Dockerfile`
5. **环境变量**（在 Railway 控制台设置）：
   ```
   PORT=8000
   ENVIRONMENT=production
   LOG_LEVEL=info
   CORS_ORIGINS=["*"]
   ```

6. 点击部署，Railway 会自动分配域名

**注意：**
- Railway 免费套餐每月 5 美元额度（约 500 小时运行）
- 比 Render 更快（无冷启动），但额度更有限

---

## 🚀 方案 3: 部署到 Zeabur

Zeabur 是中国开发者友好的平台（速度快，支持中文）。

1. 访问 https://zeabur.com 并登录
2. 创建新项目
3. 从 GitHub 导入仓库
4. Zeabur 会自动检测 `Dockerfile` 并部署
5. **环境变量**：
   ```
   PORT=8000
   ENVIRONMENT=production
   CORS_ORIGINS=["*"]
   ```

6. 分配域名，部署完成

---

## 🧪 本地测试云端配置

在推送到云端之前，先在本地测试 Docker 构建：

```bash
# 构建镜像
docker build -t prisma-research-agent .

# 运行容器（测试 PORT 变量注入）
docker run -p 8000:8000 -e PORT=8000 -e CORS_ORIGINS='["*"]' prisma-research-agent

# 测试健康检查
curl http://localhost:8000/api/health
```

---

## 📝 部署后验证清单

- [ ] 后端 `/api/health` 端点返回 200
- [ ] 前端可以正常加载并显示界面
- [ ] 前端 API Settings 可以保存 DeepSeek API key
- [ ] 输入中文主题（如 "深度学习"）并运行，验证：
  - [ ] WebSocket 连接成功，实时日志显示
  - [ ] 能检索到论文
  - [ ] **综述会以中文显示在界面上**（这是本次修复的重点）
  - [ ] 可以下载 ZIP 文件

---

## 🔐 安全提示

1. **API Keys 管理**：
   - 用户的 API keys（OpenAI、DeepSeek、Tavily）存储在**浏览器 localStorage**
   - 通过 HTTP header `X-API-Keys` 传递给后端
   - 后端**从不存储**这些 keys（BYOK 架构）

2. **CORS 配置**：
   - 生产环境设置 `CORS_ORIGINS=["*"]` 以允许任何前端访问
   - 如果你只想限制特定前端，改为：
     ```
     CORS_ORIGINS=["https://你的前端.vercel.app"]
     ```

3. **.env 文件**：
   - 本地的 `.env` 文件**不会被推送**到 GitHub（已受 `.gitignore` 保护）
   - 云端环境变量需要在平台控制台手动设置

---

## 🐛 常见问题

### Q: Render 后端首次访问很慢？
**A**: 免费套餐会休眠。首次访问需要 30-60 秒唤醒，之后正常。可以用 UptimeRobot 每 5 分钟 ping 一次保持唤醒（但会消耗额度）。

### Q: 前端无法连接到后端？
**A**: 检查 Vercel 环境变量 `NEXT_PUBLIC_API_URL` 是否设置正确，必须是后端的完整 URL（带 `https://` 和 `/api`）。

### Q: CORS 错误？
**A**: 确认后端环境变量 `CORS_ORIGINS=["*"]` 已设置。

### Q: 综述没有显示中文？
**A**: 本次修复已解决！只要输入的主题包含中文字符（如 "深度学习"），后端会自动：
   1. 用 DeepSeek 将主题翻译成英文检索词（因为 OpenAlex/PubMed 等索引是英文的）
   2. 检索论文后，生成综述时使用**中文 prompt**
   3. 前端会在 "Literature Review Summary" 区域显示中文综述

---

## 📚 相关文档

- [Render 文档](https://render.com/docs)
- [Vercel 文档](https://vercel.com/docs)
- [Railway 文档](https://docs.railway.app)
- [Zeabur 文档](https://zeabur.com/docs)
- [FastAPI 部署](https://fastapi.tiangolo.com/deployment/)

---

## 🎉 完成！

部署完成后，你的论文自动化程序将 24/7 运行在云端！

- 后端处理文献检索和 AI 分析
- 前端提供用户界面
- 关闭笔记本电脑后依然可以访问

任何问题可以查看各平台的日志进行调试。
