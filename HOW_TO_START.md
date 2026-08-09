# 🚀 PRISMA 应用 - 启动方式

## ✅ 应用已修复完成

所有问题已解决，应用现在可以启动！

---

## 🎯 推荐启动方式

### 方式 1: 最简单 (双击运行)

在 Windows 文件管理器中找到项目根目录，双击:

```
RUN.cmd
```

这会自动：
- ✓ 激活虚拟环境
- ✓ 安装依赖 (如需要)
- ✓ 启动后端 (端口 8000)
- ✓ 启动前端 (端口 3000)

---

## 💻 其他启动方式

### 方式 2: 使用 PowerShell (更可靠)

打开 PowerShell，进入项目目录：

```powershell
cd D:\论文自动话程序界面
.\START_APP.ps1
```

### 方式 3: 手动启动 (完全控制)

**终端 1 - 后端**:
```bash
cd D:\论文自动话程序界面
venv\Scripts\activate
python -m uvicorn backend.main:app --reload --port 8000
```

**终端 2 - 前端**:
```bash
cd D:\论文自动话程序界面\frontend
npm run dev
```

---

## 🌐 访问应用

启动后在浏览器中打开：

```
http://localhost:3000
```

其他地址：
- 后端 API: http://localhost:8000
- API 文档: http://localhost:8000/docs

---

## ✅ 验证启动成功

### 后端窗口应显示：
```
INFO:     Uvicorn running on http://127.0.0.1:8000
INFO:     Application startup complete.
```

### 前端窗口应显示：
```
✓ Ready in Xs
```

### 浏览器应显示：
- PRISMA 应用主界面
- 右上角有 "API Settings" 按钮

---

## ❌ 如果启动失败

### 问题 1: "找不到 python" 或 "找不到 npm"
- 安装 Python: https://www.python.org/
- 安装 Node.js: https://nodejs.org/

### 问题 2: "端口已被占用"
```bash
# 后端使用不同端口
python -m uvicorn backend.main:app --port 8001

# 前端使用不同端口
cd frontend && npm run dev -- -p 3001
```

### 问题 3: "Permission denied" (PowerShell)
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## 📖 需要帮助？

- **快速参考**: 查看 `QUICK_FIX.md`
- **完整故障排除**: 查看 `SETUP_GUIDE_FIXED.md`
- **所有文档**: 查看 `INDEX.md`

---

**现在就启动吧！** 🚀

```
RUN.cmd
```

然后打开: **http://localhost:3000**
