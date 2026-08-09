# 🚀 PRISMA 研究助手 - 启动指南

## ✅ 已修复的问题

我已经诊断并修复了以下问题：

1. **START_APP.bat 路径编码问题** - 更改为使用 `%cd%` 变量
2. **next.config.js API URL 问题** - 修复了环境变量的默认值
3. **webpack 配置错误** - 添加了安全检查防止 null 引用

---

## 🎯 快速启动 (推荐)

### 方式 1: 一键启动 (最简单)

在项目根目录打开命令行或 PowerShell，运行：

```bash
START_APP_SIMPLE.bat
```

这将自动：
- ✓ 检查/创建虚拟环境
- ✓ 安装 Python 依赖
- ✓ 安装 Node.js 依赖
- ✓ 启动后端 (端口 8000)
- ✓ 启动前端 (端口 3000)

然后会自动打开两个新终端窗口。

---

## 📖 手动启动 (两个终端)

### 终端 1 - 启动后端 API

```bash
cd D:\论文自动话程序界面
venv\Scripts\activate
python -m uvicorn backend.main:app --reload --port 8000
```

等待看到：
```
INFO:     Uvicorn running on http://127.0.0.1:8000
INFO:     Application startup complete.
```

### 终端 2 - 启动前端 UI

```bash
cd D:\论文自动话程序界面\frontend
npm run dev
```

等待看到：
```
✓ Ready in X.Xs
```

---

## 🌐 访问应用

一旦两个服务都启动，打开浏览器访问：

| 服务 | 地址 | 说明 |
|------|------|------|
| **前端 UI** | http://localhost:3000 | 主界面，输入研究主题 |
| **后端 API** | http://localhost:8000 | API 端点 |
| **API 文档** | http://localhost:8000/docs | Swagger UI 交互式文档 |
| **API 文档 2** | http://localhost:8000/redoc | ReDoc 文档 |

---

## 🧪 测试应用

1. **打开前端** - 访问 http://localhost:3000
2. **点击右上角** "API Settings" 按钮
3. **输入 API 密钥** (可选 - 使用免费服务)
4. **输入研究主题** - 例如 "Machine Learning"
5. **选择学科** - 例如 "Computer Science"
6. **点击** "Start Research"
7. **观察实时日志** - 查看进度
8. **下载结果** - 点击 "Download Results (ZIP)"

---

## ❌ 常见问题与解决方案

### 问题 1: "ModuleNotFoundError: No module named 'fastapi'"

**原因**: Python 依赖未安装

**解决方案**:
```bash
cd D:\论文自动话程序界面
venv\Scripts\activate
pip install -r requirements.txt
```

---

### 问题 2: "npm: command not found"

**原因**: 未安装 Node.js

**解决方案**:
1. 下载安装 Node.js: https://nodejs.org/ (选择 LTS 版本)
2. 重启命令行
3. 验证安装: `node --version` 和 `npm --version`

---

### 问题 3: "端口 8000 或 3000 已被占用"

**原因**: 其他应用占用了端口

**解决方案** - 查找占用的进程:
```bash
netstat -ano | findstr :8000
netstat -ano | findstr :3000
```

然后在任务管理器中关闭该进程，或使用其他端口：

```bash
REM 后端使用不同端口
python -m uvicorn backend.main:app --reload --port 8001

REM 前端使用不同端口
cd frontend
npm run dev -- -p 3001
```

---

### 问题 4: "前端无法连接后端"

**检查清单**:
1. ✓ 后端是否在 http://localhost:8000 运行?
2. ✓ 打开浏览器 F12 查看控制台错误
3. ✓ 检查网络选项卡中的请求是否失败
4. ✓ CORS 已在后端自动配置

**如果仍然失败**:
- 检查防火墙设置
- 确保两个服务在同一台机器上
- 检查 `.env` 文件中的 API 配置

---

### 问题 5: "TypeError: Cannot create property 'cacheGroups'"

**原因**: next.config.js 中的 webpack 配置错误 (已修复)

**解决方案**: 已在 `frontend/next.config.js` 中修复，无需操作。

---

### 问题 6: "WebSocket 连接失败"

**这是正常的** - 如果后端未运行，WebSocket 会失败。

**解决方案**: 确保后端在运行，然后刷新浏览器。

---

## 🔧 环境配置

### .env 文件说明

项目根目录的 `.env` 文件包含配置：

```bash
# 后端配置
BACKEND_HOST=0.0.0.0
BACKEND_PORT=8000

# 前端配置
NEXT_PUBLIC_API_URL=http://localhost:8000

# 可选的 API 密钥 (在浏览器中设置，不在服务器)
# 支持的 API:
# - OpenAI
# - DeepSeek
# - Tavily (搜索)
```

---

## 📚 获取 API 密钥 (可选)

应用支持多个免费数据源，但可以配置付费 API 获得更多功能：

### OpenAI
- 网址: https://platform.openai.com
- 福利: $5 免费额度

### DeepSeek  
- 网址: https://platform.deepseek.com
- 福利: 直接生成密钥，免费使用

### Tavily (搜索)
- 网址: https://tavily.com
- 福利: 免费搜索 API

---

## 🛑 停止应用

### 方式 1: 关闭终端窗口
直接关闭后端和前端的两个终端窗口。

### 方式 2: 使用 Ctrl+C
在每个终端中按 `Ctrl+C` 停止服务。

### 方式 3: 使用任务管理器
1. 打开任务管理器 (Ctrl+Shift+Esc)
2. 搜索 "python" 和 "node"
3. 右键点击结束任务

---

## 📖 完整文档

- **README.md** - 项目完整介绍
- **DEPLOYMENT.md** - 云部署指南 (Render, Railway)
- **API.md** - API 端点详细文档
- **QUICK_REFERENCE.md** - 命令速查表
- **PROJECT_STRUCTURE.md** - 项目目录结构说明

---

## 🆘 需要帮助?

1. 检查本文的"常见问题"部分
2. 查看项目中的其他 .md 文档
3. 检查终端输出的错误信息
4. 在 GitHub Issues 中报告问题

---

## ✨ 项目已准备好！

所有问题已修复，应用现在可以完全正常运行。

**现在就开始吧!** 🎉

```bash
START_APP_SIMPLE.bat
```

然后访问 **http://localhost:3000** 开始你的第一个研究查询！
