# PRISMA Deep Research Agent

## Overview

Full-stack automated literature review system with BYOK (Bring-Your-Own-Key) API management. Deploy to production with **zero server costs** using free cloud platforms.

### Key Features

✨ **BYOK Architecture**
- User-managed API keys (never stored on server)
- Support for OpenAI, Anthropic, DeepSeek, Tavily, Serper
- Secure localStorage-based key management

📚 **Multi-Source Literature Search**
- OpenAlex (free, no auth)
- PubMed (biomedical research)
- arXiv (computer science)
- Tavily Search (web search with BYOK)
- Crossref (research metadata)
- Semantic Scholar (research papers)

🎯 **Production-Ready Stack**
- FastAPI backend with async support
- Next.js frontend with real-time updates
- WebSocket for live agent logs
- Docker & cloud deployment configs
- GitHub Actions CI/CD pipeline

🚀 **Cloud-Ready**
- Deploy to Render, Railway, or self-hosted VPS
- Free tier compatible
- Auto-scaling and health checks
- Comprehensive monitoring

---

## Quick Start

### Local Development

```bash
# Setup
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt

cd frontend
npm install
cd ..

# Development (separate terminals)
# Terminal 1
python -m uvicorn backend.main:app --reload

# Terminal 2
cd frontend && npm run dev
```

**Access**: http://localhost:3000

### Docker

```bash
docker-compose up -d
```

---

## Deployment

### GitHub Setup (Automated)

```bash
chmod +x setup_github.sh
./setup_github.sh
```

### Cloud Deployment

**Render (Recommended - FREE)**

1. https://render.com → Sign in with GitHub
2. New → Web Service
3. Connect `prisma-research-agent` repository
4. Auto-configure with `render.yaml`
5. Deploy!

**See `DEPLOYMENT.md` for:**
- Railway setup
- VPS/Docker hosting
- CI/CD configuration
- BYOK API key management
- Troubleshooting

---

## Architecture

```
┌─────────────────────┐
│   Next.js Frontend  │
│  - Query interface  │
│  - API Settings UI  │
│  - Real-time logs   │
│  - Results viewer   │
└──────────┬──────────┘
           │ (HTTPS/WebSocket)
           │
┌──────────┴──────────────────┐
│    FastAPI Backend          │
├─────────────────────────────┤
│ • Research Router           │
│ • Literature Engine         │
│ • WebSocket Manager         │
│ • File Service              │
└──────────┬──────────────────┘
           │
   ┌───────┴────────────────────────┐
   │                                │
┌──┴──┐ ┌──────┐ ┌───────┐ ┌──────┐
│ OAI │ │ ANTH │ │DeepSeek│ │BYOK  │
│ API │ │ API  │ │ API    │ │Keys  │
└─────┘ └──────┘ └───────┘ └──────┘
   │
   ├─ OpenAlex (free)
   ├─ PubMed (free)
   ├─ arXiv (free)
   ├─ Tavily (BYOK)
   └─ Serper (BYOK)
```

---

## Project Structure

```
prisma-research-agent/
├── backend/
│   ├── main.py                 # FastAPI app
│   ├── config.py               # Settings
│   ├── routers/
│   │   ├── health.py          # Health checks
│   │   ├── research.py        # Research endpoints
│   │   └── files.py           # File download
│   └── services/
│       ├── literature_engine.py
│       └── websocket_manager.py
├── frontend/
│   ├── app/
│   │   ├── page.tsx           # Main UI
│   │   ├── layout.tsx         # Root layout
│   │   ├── globals.css        # Styles
│   │   └── components/
│   │       ├── ApiSettingsModal.tsx
│   │       ├── ResearchLogs.tsx
│   │       └── ResultsRenderer.tsx
│   └── package.json
├── Dockerfile                  # Multi-stage build
├── docker-compose.yml          # Local development
├── render.yaml                 # Render.com config
├── railway.json               # Railway config
├── requirements.txt           # Python dependencies
├── environment.yml            # Conda environment
├── setup_github.sh            # GitHub setup script
├── DEPLOYMENT.md              # Deployment guide
└── README.md                  # This file
```

---

## API Reference

### Research Endpoint

```http
POST /api/research/start
X-API-Keys: {"openai": "sk-...", "tavily": "tvly-..."}

{
  "topic": "Machine Learning in Healthcare",
  "discipline": "Computer Science",
  "depth": "comprehensive",
  "max_papers": 50,
  "api_keys": {...}
}
```

### WebSocket (Live Logs)

```
ws://localhost:8000/ws/agent-logs
```

Receive real-time agent status:
```json
{
  "task_id": "research_...",
  "status": "searching",
  "message": "Found 45 papers from OpenAlex"
}
```

### Health Check

```http
GET /api/health

{
  "status": "healthy",
  "service": "PRISMA Deep Research Agent",
  "version": "1.0.0"
}
```

---

## Security

✅ **No Server-Side Secrets**
- All API keys stored in browser
- Keys passed only in request headers
- Backend never persists keys

✅ **CORS Protection**
- Configured for deployed domain only
- Prevents unauthorized cross-origin requests

✅ **HTTPS/WSS Required**
- All production connections encrypted
- Valid SSL certificates

✅ **Input Validation**
- Pydantic models validate all inputs
- Request size limits

---

## 🔧 LLM API 配置指南 | LLM API Configuration

本项目支持灵活的 LLM API 配置，可以无缝切换以下后端：

### 支持的 LLM 后端

| 后端类型 | 适用场景 | 配置方式 |
|---------|---------|---------|
| **DeepSeek 官方云端** | 生产环境（默认） | 无需配置，开箱即用 |
| **本地 Ollama** | 离线研究、隐私保护 | 设置环境变量 |
| **自定义 API 端点** | 企业内网、代理服务 | 设置环境变量 |

### 环境变量配置

通过以下环境变量控制 LLM API 行为：

```bash
# 1. DeepSeek 官方云端（默认，无需设置）
# API_BASE_URL=https://api.deepseek.com/v1
# MODEL_NAME=deepseek-chat
# API_KEY=  # 用户通过前端 BYOK 提供

# 2. 本地 Ollama（离线运行）
export API_BASE_URL=http://localhost:11434/v1
export MODEL_NAME=llama2
# 或其他 Ollama 模型: mistral, codellama, qwen 等

# 3. 自定义 API 端点（企业部署）
export API_BASE_URL=https://your-proxy.example.com/v1
export MODEL_NAME=your-custom-model
export API_KEY=your-api-key  # 可选，如果端点需要认证
```

### Ollama 本地部署步骤

如果你想完全离线运行（不依赖云端 API）：

1. **安装 Ollama**
   ```bash
   # macOS/Linux
   curl -fsSL https://ollama.com/install.sh | sh
   
   # Windows: 下载安装包
   # https://ollama.com/download
   ```

2. **下载模型**
   ```bash
   ollama pull llama2        # 7B 模型，推荐
   # 或
   ollama pull qwen:7b       # 中文友好
   ollama pull mistral       # 性能更好
   ```

3. **启动 Ollama 服务**
   ```bash
   ollama serve
   # 默认监听 http://localhost:11434
   ```

4. **配置本项目使用 Ollama**
   
   **方式 1: 环境变量（推荐）**
   ```bash
   # Linux/macOS
   export API_BASE_URL=http://localhost:11434/v1
   export MODEL_NAME=llama2
   
   # Windows PowerShell
   $env:API_BASE_URL="http://localhost:11434/v1"
   $env:MODEL_NAME="llama2"
   
   # Windows CMD
   set API_BASE_URL=http://localhost:11434/v1
   set MODEL_NAME=llama2
   ```
   
   **方式 2: .env 文件**
   ```bash
   # 在项目根目录创建 .env 文件
   echo "API_BASE_URL=http://localhost:11434/v1" >> .env
   echo "MODEL_NAME=llama2" >> .env
   ```

5. **启动项目**
   ```bash
   # 后端会自动读取环境变量
   python -m uvicorn backend.main:app --reload
   
   # 前端正常启动
   cd frontend && npm run dev
   ```

### 云端部署时的配置

在 Render、Railway、Zeabur 等平台上，通过控制台设置环境变量：

**使用官方 DeepSeek（默认）：**
```
# 无需设置，或显式设置：
API_BASE_URL=https://api.deepseek.com/v1
MODEL_NAME=deepseek-chat
```

**使用自定义端点：**
```
API_BASE_URL=https://your-llm-proxy.com/v1
MODEL_NAME=your-model
API_KEY=your-server-api-key  # 可选
```

### API 密钥优先级

系统有两层 API key 管理：

1. **用户 BYOK（优先）**: 用户在前端 "API Settings" 输入的 key
2. **服务器环境变量（备用）**: `API_KEY` 环境变量

优先级规则：
- 如果用户提供了 key（BYOK），使用用户的 key
- 如果用户未提供 key，回退到服务器 `API_KEY` 环境变量
- 如果两者都没有，部分功能（翻译、综述生成）会降级或跳过

### 配置验证

检查当前配置是否生效：

```bash
python -c "from backend.api_config import get_api_config; import json; print(json.dumps(get_api_config(), indent=2))"
```

输出示例：
```json
{
  "base_url": "http://localhost:11434/v1",
  "api_key": "",
  "model": "llama2"
}
```

### 性能对比

| LLM 后端 | 速度 | 成本 | 中文支持 | 离线 |
|---------|------|------|---------|------|
| DeepSeek 云端 | ⚡⚡⚡ | 💰 低 | ✅ 优秀 | ❌ |
| Ollama llama2 | ⚡⚡ | 💰 免费 | ⚠️ 一般 | ✅ |
| Ollama qwen | ⚡⚡ | 💰 免费 | ✅ 优秀 | ✅ |
| 自定义端点 | 取决于服务器 | 取决于定价 | 取决于模型 | ❌ |

---

## Environment Variables

```env
# Backend
ENVIRONMENT=production
DEBUG=false
LOG_LEVEL=info
PORT=8000
CORS_ORIGINS=["https://your-domain.com"]

# Frontend
NEXT_PUBLIC_API_URL=https://your-api-domain.com/api
NODE_ENV=production
```

---

## Supported API Providers

| Provider | Model | Free Tier | BYOK |
|----------|-------|-----------|------|
| **OpenAI** | GPT-4, GPT-3.5 | $5 credit | ✅ |
| **Anthropic** | Claude 3 | $5 credit | ✅ |
| **DeepSeek** | DeepSeek-V2 | Generous | ✅ |
| **Tavily** | Web Search | 1K queries/mo | ✅ |
| **Serper** | Google Search | 100/mo | ✅ |

---

## Costs

**Monthly Breakdown:**

| Item | Cost |
|------|------|
| Render Hosting | $0 (< 750 hrs free tier) |
| Railway Hosting | $0 ($5 free credit) |
| API Usage | $0-20 (optional, BYOK) |
| Custom Domain | $0-15 |
| **Total** | **$0-35** |

---

## Development

### Running Tests

```bash
pytest backend/tests/ -v
```

### Code Quality

```bash
flake8 backend/ --max-line-length=127
black backend/ --check
```

### Building Frontend

```bash
cd frontend
npm run build
npm start
```

---

## Deployment Checklist

- [ ] Create GitHub repository
- [ ] Configure cloud platform account
- [ ] Set environment variables
- [ ] Add API key secrets (if using CI/CD)
- [ ] Deploy backend
- [ ] Deploy frontend
- [ ] Test health endpoints
- [ ] Verify WebSocket connection
- [ ] Add custom domain (optional)
- [ ] Enable HTTPS/SSL

---

## Troubleshooting

**Frontend can't reach backend?**
- Check `NEXT_PUBLIC_API_URL` matches backend domain
- Verify CORS_ORIGINS includes frontend URL
- Check browser console for errors

**WebSocket fails?**
- Ensure backend supports WebSocket (not all load balancers do)
- Use HTTP/2 or configure proxy correctly

**Out of memory?**
- Reduce `max_papers` limit
- Enable pagination
- Use connection pooling

---

## Contributing

1. Fork repository
2. Create feature branch (`git checkout -b feature/amazing`)
3. Commit changes (`git commit -m "Add amazing feature"`)
4. Push to branch (`git push origin feature/amazing`)
5. Open Pull Request

---

## License

MIT License - see LICENSE file

---

## Support

- 📖 **Documentation**: See DEPLOYMENT.md
- 🐛 **Issues**: GitHub Issues
- 💬 **Discussions**: GitHub Discussions
- 📧 **Email**: support@prisma.local

---

**Built with ❤️ for researchers worldwide**
