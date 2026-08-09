# ⚡ 快速参考卡片

## 🎯 一句话总结

已修复了 3 个关键问题（路径编码、API 配置、webpack 配置），应用现在可以完全运行。

---

## 🚀 快速启动 (30 秒)

```bash
# 只需运行这一个命令:
START_APP_SIMPLE.bat

# 然后打开浏览器:
http://localhost:3000
```

---

## 📋 修复清单

| # | 问题 | 文件 | 状态 |
|---|------|------|------|
| 1 | 路径编码 (`???????`) | START_APP.bat | ✅ 固定 |
| 2 | API URL 配置 | frontend/next.config.js | ✅ 固定 |
| 3 | webpack 配置崩溃 | frontend/next.config.js | ✅ 固定 |

---

## 🌐 重要 URL

```
前端:      http://localhost:3000
后端 API:  http://localhost:8000
API 文档:  http://localhost:8000/docs
```

---

## ⚠️ 如果还是不行

### 检查清单
- [ ] Python 3.x 已安装？ → `python --version`
- [ ] Node.js 已安装？ → `node --version`
- [ ] 端口 8000/3000 空闲？ → `netstat -ano | findstr :8000`

### 手动启动 (完全控制)

**终端 A - 后端**:
```bash
cd D:\论文自动话程序界面
venv\Scripts\activate
python -m uvicorn backend.main:app --reload --port 8000
```

**终端 B - 前端**:
```bash
cd D:\论文自动话程序界面\frontend
npm run dev
```

---

## 📖 完整指南

- **FIX_SUMMARY.md** - 修复详情
- **SETUP_GUIDE_FIXED.md** - 完整故障排除
- **RUN_NOW.md** - 原始启动指南

---

**现在就试试吧！** 🎉
