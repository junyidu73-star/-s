# Project Structure Guide

Complete directory and file organization for PRISMA Deep Research Agent.

## Directory Tree

```
prisma-research-agent/
├── .github/
│   └── workflows/
│       └── deploy.yml                 # GitHub Actions CI/CD pipeline
│
├── backend/                           # FastAPI backend
│   ├── __init__.py                   # Package marker
│   ├── __version__.py                # Version info
│   ├── main.py                       # FastAPI application entry point
│   ├── config.py                     # Configuration and settings
│   ├── models.py                     # Pydantic models & schemas
│   ├── routers/                      # API route handlers
│   │   ├── __init__.py
│   │   ├── health.py                 # Health check endpoints
│   │   ├── research.py               # Research endpoints
│   │   └── files.py                  # File download endpoints
│   ├── services/                     # Business logic services
│   │   ├── __init__.py
│   │   ├── literature_engine.py      # PRISMA literature search
│   │   └── websocket_manager.py      # WebSocket connection management
│   └── tests/                        # Unit and integration tests
│       ├── __init__.py
│       ├── test_api.py               # API endpoint tests
│       └── test_literature_engine.py # Literature engine tests
│
├── frontend/                         # Next.js frontend
│   ├── app/                          # Next.js app directory
│   │   ├── page.tsx                  # Home page (main UI)
│   │   ├── layout.tsx                # Root layout
│   │   ├── globals.css               # Global styles
│   │   └── components/               # React components
│   │       ├── ApiSettingsModal.tsx  # API key settings modal
│   │       ├── ResearchLogs.tsx      # Live agent logs viewer
│   │       └── ResultsRenderer.tsx   # Research results display
│   ├── public/                       # Static assets
│   ├── package.json                  # NPM dependencies
│   ├── tsconfig.json                 # TypeScript config
│   ├── tailwind.config.js            # Tailwind CSS config
│   ├── postcss.config.js             # PostCSS config
│   ├── next.config.js                # Next.js config
│   ├── .eslintrc.json                # ESLint config
│   ├── .gitignore                    # Git ignore rules
│   └── Dockerfile                    # Frontend Docker image
│
├── .env.example                      # Environment template
├── .env.local (gitignored)          # Local environment
├── .gitignore                        # Git ignore rules
├── Dockerfile                        # Backend Docker image (multi-stage)
├── docker-compose.yml                # Local development compose
├── docker-compose.prod.yml           # Production compose
│
├── requirements.txt                  # Python dependencies
├── environment.yml                   # Conda environment file
│
├── setup_github.sh                   # Automated GitHub setup script
├── quickstart.sh                     # Quick start for Unix/Linux
├── quickstart.bat                    # Quick start for Windows
├── dev_server.py                     # Development server entry point
│
├── pytest.ini                        # Pytest configuration
├── render.yaml                       # Render.com deployment config
├── railway.json                      # Railway deployment config
│
├── README.md                         # Project overview
├── DEPLOYMENT.md                     # Deployment guide
├── CONTRIBUTING.md                   # Contributing guidelines
├── SECURITY.md                       # Security policy
├── LICENSE                           # MIT License
│
└── outputs/                          # Research results (generated)
└── data/                            # Data storage (generated)
└── logs/                            # Application logs (generated)
```

## File Purposes

### Backend Files

| File | Purpose |
|------|---------|
| `main.py` | FastAPI app initialization, middleware setup, routes |
| `config.py` | Settings and configuration management (Pydantic) |
| `models.py` | Request/response schemas (Pydantic models) |
| `routers/*.py` | API endpoint handlers (organized by feature) |
| `services/literature_engine.py` | PRISMA literature search implementation |
| `services/websocket_manager.py` | WebSocket connection pool management |
| `tests/*.py` | Unit and integration tests (pytest) |

### Frontend Files

| File | Purpose |
|------|---------|
| `page.tsx` | Main UI page (research query input, logs, results) |
| `layout.tsx` | Root layout and metadata |
| `globals.css` | Global Tailwind and custom styles |
| `components/*.tsx` | Reusable React components |
| `next.config.js` | Next.js build and runtime configuration |
| `tailwind.config.js` | Tailwind CSS theme and plugins |
| `tsconfig.json` | TypeScript compiler options |

### Configuration Files

| File | Purpose |
|------|---------|
| `.env.example` | Environment variables template |
| `docker-compose.yml` | Local development environment |
| `render.yaml` | Render cloud deployment config |
| `railway.json` | Railway cloud deployment config |
| `pytest.ini` | Pytest test runner configuration |

### Documentation Files

| File | Purpose |
|------|---------|
| `README.md` | Project overview, features, quick start |
| `DEPLOYMENT.md` | Cloud deployment guides for all platforms |
| `CONTRIBUTING.md` | Guidelines for contributing code |
| `SECURITY.md` | Security policies and practices |
| `LICENSE` | MIT license terms |

## Important Directories

### `/outputs`
Generated research results:
- Research reports (Markdown)
- Generated code snippets
- Paper metadata (JSON)
- Results archive (ZIP)

### `/data`
Persistent data storage:
- Cached literature results
- User sessions (if implemented)
- Configuration backups

### `/logs`
Application logs:
- `backend.log` - FastAPI logs
- `research.log` - Research task logs
- `error.log` - Error logs

## Naming Conventions

### Python

- **Modules**: `snake_case` (e.g., `literature_engine.py`)
- **Classes**: `PascalCase` (e.g., `PrismaLiteratureEngine`)
- **Functions**: `snake_case` (e.g., `search_openalex()`)
- **Constants**: `UPPER_SNAKE_CASE` (e.g., `MAX_CONNECTIONS`)

### TypeScript/JavaScript

- **Files**: `PascalCase` for components (e.g., `ApiSettingsModal.tsx`)
- **Functions**: `camelCase` (e.g., `handleStartResearch()`)
- **Constants**: `camelCase` (e.g., `apiUrl`)
- **Interfaces**: `PascalCase` with `I` prefix (e.g., `IResearchResult`)

## Adding New Features

### Backend Feature

1. Create new router in `backend/routers/<feature>.py`
2. Add Pydantic models to `backend/models.py`
3. Implement logic in `backend/services/` if needed
4. Add tests in `backend/tests/test_<feature>.py`
5. Include router in `backend/main.py`

### Frontend Feature

1. Create component in `frontend/app/components/<Feature>.tsx`
2. Add styles using Tailwind classes
3. Import and use in `frontend/app/page.tsx`
4. Test in browser at `http://localhost:3000`

### API Endpoint

1. Define request model in `models.py`
2. Create route in appropriate `routers/<name>.py`
3. Add response schema in `models.py`
4. Write test in `backend/tests/`
5. Document in API docs (Swagger at `/docs`)

## Branching Strategy

```
main (production)
└── develop (integration)
    ├── feature/literature-sources
    ├── feature/api-improvements
    ├── fix/websocket-timeout
    └── docs/deployment-guide
```

---

For more details, see the respective documentation files.
