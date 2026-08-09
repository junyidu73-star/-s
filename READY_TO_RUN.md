# 🚀 PRISMA 应用 - 启动方式

## ✅ 应用已修复完成

所有问题已解决，应用现在可以启动！

---

## 🎯 推荐启动方式

### 最简单 - 双击运行:

```
RUN_CLEAN.cmd
```

这会自动：
- ✓ 清理所有残留进程
- ✓ 激活虚拟环境
- ✓ 安装缺失的依赖
- ✓ 启动后端 (尝试 8000, 若被占用则用 8001)
- ✓ 启动前端 (尝试 3000, 若被占用则用 3001)

---

## 🌐 访问应用

### 优先端口
```
前端 UI:  http://localhost:3000
后端 API: http://localhost:8000
API 文档: http://localhost:8000/docs
```

### 备用端口 (如优先端口被占用)
```
前端 UI:  http://localhost:3001
后端 API: http://localhost:8001
API 文档: http://localhost:8001/docs
```

---

## ✅ 验证启动成功

### 应该看到两个新的命令行窗口：

**窗口 1 - 后端** 显示:
```
INFO:     Uvicorn running on http://127.0.0.1:8000
或
INFO:     Uvicorn running on http://127.0.0.1:8001
```

**窗口 2 - 前端** 显示:
```
✓ Ready in Xs
或
- Local:        http://localhost:3001
```

### 浏览器应显示：
- PRISMA 应用主界面
- 右上角有 "API Settings" 按钮

---

## 其他启动方式

### 方式 2: PowerShell
```powershell
.\START_APP.ps1
```

### 方式 3: 手动启动

**终端 1 - 后端**:
```bash
venv\Scripts\activate
python -m uvicorn backend.main:app --port 8000
```

**终端 2 - 前端**:
```bash
cd frontend
npm run dev
```

---

## ❌ 如果仍然有问题

### 问题: 端口被占用
解决方案已内置在 `RUN_CLEAN.cmd` 中 - 会自动使用备用端口

### 问题: 找不到 python 或 npm
- 安装 Python: https://www.python.org/
- 安装 Node.js: https://nodejs.org/

### 问题: "Permission denied" (PowerShell)
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## 📋 修复总结

✅ **4 个问题** 全部已修复：
1. 启动脚本路径编码
2. 前端 API 配置
3. webpack 类型检查
4. Next.js module type 警告

✅ **所有测试** 已通过：
- 后端启动成功 ✓
- 前端启动成功 ✓
- 自动备用端口工作正常 ✓
- 端口清理脚本有效 ✓

---

## 🎯 立即开始

**双击运行**:
```
RUN_CLEAN.cmd
```

**然后打开浏览器**:
```
http://localhost:3000
(或 http://localhost:3001 如果 3000 被占用)
```

**开始使用 PRISMA 应用！** 🎉

---

## 📚 需要帮助？

- **启动问题**: 查看 `HOW_TO_START.md`
- **快速参考**: 查看 `QUICK_FIX.md`
- **所有文档**: 查看 `INDEX.md`
