# QUICK REFERENCE

Fast lookup guide for PRISMA Deep Research Agent.

## Start Development

```bash
# Quick start (auto-setup)
bash quickstart.sh          # macOS/Linux
.\quickstart.bat            # Windows

# Manual start
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cd frontend && npm install && cd ..

# Terminal 1: Backend
python -m uvicorn backend.main:app --reload

# Terminal 2: Frontend  
cd frontend && npm run dev

# Access: http://localhost:3000
```

## Docker Quick Start

```bash
# Build and start
docker-compose up -d

# View logs
docker-compose logs -f backend
docker-compose logs -f frontend

# Stop
docker-compose down

# Clean everything
docker-compose down -v
```

## GitHub Setup

```bash
chmod +x setup_github.sh
./setup_github.sh
```

## Deploy to Cloud

### Render (FREE - Recommended)
1. https://render.com → New Web Service
2. Connect GitHub repo
3. Auto-uses `render.yaml`
4. Deploy!

### Railway
1. https://railway.app → New Project
2. Select GitHub repo
3. Auto-configures from `railway.json`

## Project Structure

```
backend/          → FastAPI API server
  ├── main.py    → App entry point
  ├── config.py  → Settings
  ├── models.py  → Request/response schemas
  ├── routers/   → Endpoints (health, research, files)
  ├── services/  → Business logic (literature engine, websocket)
  └── tests/     → Unit tests

frontend/         → Next.js UI
  ├── app/page.tsx         → Main UI page
  ├── components/          → React components
  └── package.json        → Dependencies

docs/             → Documentation
  ├── README.md           → Overview
  ├── DEPLOYMENT.md       → Cloud deployment guides
  ├── API.md              → API reference
  ├── SECURITY.md         → Security policy
  └── CONTRIBUTING.md     → Contribution guide

configs/          → Deployment & CI/CD
  ├── Dockerfile          → Backend image
  ├── frontend/Dockerfile → Frontend image
  ├── docker-compose.yml  → Local dev
  ├── render.yaml         → Render config
  ├── railway.json        → Railway config
  ├── .github/workflows/  → GitHub Actions CI/CD
  └── environment.yml     → Conda environment
```

## Common Commands

### Backend

```bash
# Run dev server
python -m uvicorn backend.main:app --reload

# Run production
python -m uvicorn backend.main:app --host 0.0.0.0 --port 8000

# Test
pytest backend/tests/ -v

# Lint
flake8 backend/
black backend/
```

### Frontend

```bash
# Dev server
cd frontend && npm run dev

# Build
npm run build

# Test
npm run test

# Lint
npm run lint
```

### Docker

```bash
# Development
docker-compose up -d

# Production
docker-compose -f docker-compose.prod.yml up -d

# View logs
docker-compose logs -f

# Enter container
docker-compose exec backend bash
docker-compose exec frontend sh
```

## API Quick Reference

### Health Check
```
GET /api/health
```

### Start Research
```
POST /api/research/start
Headers: X-API-Keys: {"openai": "sk-...", "tavily": "tvly-..."}
Body: {
  "topic": "Machine Learning",
  "discipline": "Computer Science",
  "depth": "comprehensive",
  "max_papers": 50
}
```

### Get Status
```
GET /api/research/status/{task_id}
```

### Download Results
```
GET /api/files/download/{task_id}
```

### WebSocket Logs
```
WS /ws/agent-logs
```

## Environment Variables

Key variables to configure:

```env
ENVIRONMENT=production          # development or production
LOG_LEVEL=info                 # debug, info, warning, error
PORT=8000                      # Backend port
NEXT_PUBLIC_API_URL=http://... # Frontend API URL
CORS_ORIGINS=[...]             # Allowed origins
```

See `.env.example` for complete list.

## Troubleshooting

**Backend won't start**
```bash
# Check port 8000 not in use
lsof -i :8000

# Clear Python cache
find . -type d -name __pycache__ -exec rm -rf {} +

# Reinstall dependencies
pip install -r requirements.txt --force-reinstall
```

**Frontend can't reach backend**
- Check `NEXT_PUBLIC_API_URL` env var
- Verify backend is running
- Check CORS settings in `backend/config.py`

**WebSocket fails**
- Use WSS (secure) in production
- Configure nginx proxy correctly
- Check firewall rules

**Out of memory**
- Reduce `max_papers` parameter
- Set docker memory limits
- Enable pagination

**Tests failing**
```bash
pytest backend/tests/ -v -s  # Verbose with output
pytest backend/tests/test_api.py  # Specific file
pytest -k "health"  # Specific test
```

## File Locations

| What | Where |
|------|-------|
| Generated results | `/app/outputs/` |
| Data storage | `/app/data/` |
| Application logs | `/app/logs/` |
| Environment vars | `.env` |
| API keys (browser) | localStorage |

## Key Files to Edit

| Task | File |
|------|------|
| Change backend settings | `backend/config.py` |
| Add new API endpoint | `backend/routers/research.py` |
| Modify frontend UI | `frontend/app/page.tsx` |
| Update dependencies | `requirements.txt`, `frontend/package.json` |
| Deploy config | `render.yaml`, `railway.json` |

## Resources

- 📖 Full docs: `README.md`
- 🚀 Deploy guide: `DEPLOYMENT.md`
- 🔌 API reference: `API.md`
- 🔒 Security: `SECURITY.md`
- 👨‍💻 Contributing: `CONTRIBUTING.md`
- 📁 Structure: `PROJECT_STRUCTURE.md`

## Support

- 🐛 Issues: GitHub Issues
- 💬 Questions: GitHub Discussions
- 📧 Security: security@prisma.local

---

**Built with ❤️ for researchers**
