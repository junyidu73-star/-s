# PRISMA Project Initialization Checklist

Complete checklist to get your PRISMA Deep Research Agent running locally and deployed to the cloud.

## ✅ Pre-Flight Checks

- [ ] Python 3.11+ installed (`python --version`)
- [ ] Node.js 18+ installed (`node --version`)
- [ ] Git installed (`git --version`)
- [ ] GitHub CLI installed (`gh --version`)
- [ ] GitHub account created
- [ ] Docker installed (optional, for containerization)
- [ ] Text editor/IDE ready (VS Code recommended)

## ✅ Local Development Setup (5 min)

### Quick Start (Automated)

- [ ] Windows users: Run `.\quickstart.bat`
- [ ] macOS/Linux users: Run `bash quickstart.sh`
- [ ] Wait for all dependencies to install
- [ ] Verify message "Setup Complete!"

### Manual Setup

If quickstart scripts don't work:

- [ ] Create Python virtual environment
  ```bash
  python -m venv venv
  source venv/bin/activate  # or venv\Scripts\activate on Windows
  ```

- [ ] Install Python dependencies
  ```bash
  pip install -r requirements.txt
  ```

- [ ] Install frontend dependencies
  ```bash
  cd frontend
  npm install
  cd ..
  ```

- [ ] Create directories
  ```bash
  mkdir -p backend/tests outputs data logs
  ```

- [ ] Copy environment file
  ```bash
  cp .env.example .env
  ```

## ✅ Test Local Development (10 min)

### Start Backend

- [ ] Open Terminal 1
- [ ] Run: `python -m uvicorn backend.main:app --reload`
- [ ] Wait for: `Uvicorn running on http://127.0.0.1:8000`
- [ ] Verify API docs: http://localhost:8000/docs

### Start Frontend

- [ ] Open Terminal 2
- [ ] Run: `cd frontend && npm run dev`
- [ ] Wait for: `ready - started server on 0.0.0.0:3000`
- [ ] Visit: http://localhost:3000
- [ ] Verify UI loads and displays properly

### Test Basic Functionality

- [ ] Click "API Settings" button
- [ ] Modal dialog appears
- [ ] Enter test API key (any value)
- [ ] Click "Save" - message appears
- [ ] Check browser console for errors
- [ ] Reload page - key persists in localStorage
- [ ] Enter test query: "Machine Learning"
- [ ] Select discipline: "Computer Science"
- [ ] Click "Start Research" button
- [ ] Backend logs show research started
- [ ] Frontend displays task ID
- [ ] Real-time logs appear in frontend

## ✅ Run Tests & Validation (5 min)

- [ ] Backend tests
  ```bash
  pytest backend/tests/ -v
  ```
  - [ ] All tests pass or are skipped
  - [ ] No errors in output

- [ ] Health check
  ```bash
  curl http://localhost:8000/api/health
  ```
  - [ ] Returns `{"status": "healthy", ...}`

- [ ] Code quality (optional)
  ```bash
  flake8 backend/ --max-line-length=127
  ```
  - [ ] No critical errors

## ✅ GitHub Repository Setup (10 min)

### Automated Setup (Recommended)

- [ ] Make script executable:
  ```bash
  chmod +x setup_github.sh
  ```

- [ ] Run setup script:
  ```bash
  ./setup_github.sh
  ```

- [ ] Follow prompts:
  - [ ] Authenticate with GitHub if prompted
  - [ ] Enter repository name (or use default)
  - [ ] Watch repo creation progress
  - [ ] Code auto-pushed to GitHub

- [ ] Verify on GitHub
  - [ ] Visit https://github.com/YOUR_USERNAME
  - [ ] Find `prisma-research-agent` repository
  - [ ] All files are present
  - [ ] Main branch is default

### Manual GitHub Setup (If automated fails)

- [ ] Initialize Git locally:
  ```bash
  git init
  git config user.name "Your Name"
  git config user.email "your.email@example.com"
  ```

- [ ] Create first commit:
  ```bash
  git add .
  git commit -m "Initial commit: PRISMA Deep Research Agent"
  ```

- [ ] Create GitHub repository:
  - [ ] Go to https://github.com/new
  - [ ] Name: `prisma-research-agent`
  - [ ] Description: "Full-stack automated literature review with BYOK API management"
  - [ ] Visibility: Public
  - [ ] Create repository

- [ ] Push code:
  ```bash
  git remote add origin https://github.com/YOUR_USERNAME/prisma-research-agent.git
  git branch -M main
  git push -u origin main
  ```

- [ ] Verify on GitHub
  - [ ] All files present
  - [ ] Ready for deployment

## ✅ Cloud Deployment Setup (15-30 min)

### Deploy to Render (Recommended - FREE)

**Why Render?**
- Free tier: 750 hours/month (basically free)
- Auto-deploys from GitHub
- One-click setup
- No credit card needed for free tier

**Steps:**

- [ ] Go to https://render.com
- [ ] Click "Sign Up"
- [ ] Select "Sign up with GitHub"
- [ ] Authorize Render to access your GitHub account
- [ ] Go to Dashboard
- [ ] Click "New +" button
- [ ] Select "Web Service"
- [ ] Select "Connect repository" → `prisma-research-agent`
- [ ] Configure:
  - [ ] **Name**: `prisma-research-agent`
  - [ ] **Environment**: `Python 3`
  - [ ] **Region**: Choose nearest to you
  - [ ] **Branch**: `main`
  - [ ] **Build Command**: 
    ```
    pip install -r requirements.txt
    ```
  - [ ] **Start Command**:
    ```
    uvicorn backend.main:app --host 0.0.0.0 --port $PORT
    ```
- [ ] Click "Create Web Service"
- [ ] Wait 2-3 minutes for first deploy
- [ ] Check URL format: `https://prisma-research-agent.onrender.com`
- [ ] Click URL to verify deployment
- [ ] Check `/api/health` endpoint:
  ```
  https://prisma-research-agent.onrender.com/api/health
  ```
- [ ] Verify response: `{"status": "healthy", ...}`

### Deploy to Railway (Alternative - FREE tier)

**Alternative for Render:**
- [ ] Go to https://railway.app
- [ ] Click "Sign Up"
- [ ] Select "Sign up with GitHub"
- [ ] Authorize Railway
- [ ] Click "Create New Project"
- [ ] Select "Deploy from GitHub repo"
- [ ] Find and select `prisma-research-agent`
- [ ] Railway auto-detects `railway.json`
- [ ] Wait for deployment to complete
- [ ] Railway assigns a URL automatically
- [ ] Test deployed app

### Self-Hosted Option (Advanced)

For VPS providers (DigitalOcean, Linode, AWS EC2):

- [ ] SSH into server
- [ ] Install Docker:
  ```bash
  curl -fsSL https://get.docker.com -o get-docker.sh
  sh get-docker.sh
  ```
- [ ] Clone repository:
  ```bash
  git clone https://github.com/YOUR_USERNAME/prisma-research-agent.git
  cd prisma-research-agent
  ```
- [ ] Start with Docker Compose:
  ```bash
  docker-compose -f docker-compose.prod.yml up -d
  ```
- [ ] Setup Nginx reverse proxy
- [ ] Enable HTTPS with Let's Encrypt
- [ ] See **DEPLOYMENT.md** for detailed VPS guide

## ✅ Post-Deployment Testing

After cloud deployment:

- [ ] Access deployed app in browser
- [ ] Check health endpoint:
  ```bash
  curl https://your-app-url.com/api/health
  ```
- [ ] Click "API Settings"
- [ ] Add test API keys
- [ ] Submit a research query
- [ ] Check WebSocket logs in real-time
- [ ] Monitor backend logs (Render/Railway dashboard)
- [ ] Verify results download works
- [ ] Test on mobile device (if applicable)

## ✅ Configuration & Environment

### Local Environment (.env)

- [ ] Copy `.env.example` to `.env`
- [ ] Review all settings
- [ ] Customize if needed:
  - [ ] `ENVIRONMENT=development` (for local dev)
  - [ ] `LOG_LEVEL=debug` (for troubleshooting)
  - [ ] `PORT=8000` (backend port)
  - [ ] `NEXT_PUBLIC_API_URL=http://localhost:8000/api` (frontend points to backend)

### Cloud Environment

For Render:
- [ ] Go to Service settings → Environment
- [ ] Add/verify variables:
  - [ ] `ENVIRONMENT=production`
  - [ ] `LOG_LEVEL=info`
  - [ ] `PYTHONUNBUFFERED=1`
  - [ ] `CORS_ORIGINS=["https://your-app-url.com"]`

For Railway:
- [ ] Check auto-configured variables in dashboard
- [ ] Verify `NEXT_PUBLIC_API_URL` points to backend

## ✅ API Keys & Security

### Get Free API Keys

- [ ] **OpenAI**:
  - [ ] Go to https://platform.openai.com
  - [ ] Sign up
  - [ ] Claim $5 free credit
  - [ ] Create API key in "API keys" section
  - [ ] Copy key (save securely)

- [ ] **Anthropic Claude** (Optional):
  - [ ] Go to https://console.anthropic.com
  - [ ] Sign up
  - [ ] Claim $5 free credit
  - [ ] Create API key
  - [ ] Copy key

- [ ] **DeepSeek** (Optional):
  - [ ] Go to https://platform.deepseek.com
  - [ ] Sign up
  - [ ] Create API key
  - [ ] Copy key (generous free tier)

- [ ] **Tavily Search** (Optional):
  - [ ] Go to https://tavily.com
  - [ ] Sign up (free tier: 1000 queries/month)
  - [ ] Create API key
  - [ ] Copy key

### Use API Keys in App

- [ ] In frontend, click "API Settings"
- [ ] Paste each API key into corresponding field
- [ ] Click "Save"
- [ ] Keys stored locally in browser (never sent to server)
- [ ] Start research query - it will use your keys

## ✅ Documentation Review

- [ ] Read **README.md** for overview
- [ ] Bookmark **DEPLOYMENT.md** for reference
- [ ] Review **API.md** for API endpoints
- [ ] Check **QUICK_REFERENCE.md** for commands
- [ ] Review **SECURITY.md** for best practices
- [ ] Share **CONTRIBUTING.md** if collaborating

## ✅ Git Workflow Setup

- [ ] Create main branch (already done)
- [ ] (Optional) Create develop branch:
  ```bash
  git checkout -b develop
  git push -u origin develop
  ```

- [ ] (Optional) Setup branch protection on GitHub:
  - [ ] Go to repo → Settings → Branches
  - [ ] Add branch protection rule for `main`
  - [ ] Require 1 pull request review
  - [ ] Require status checks (tests)

## ✅ Monitoring & Logs

### During Development

- [ ] Watch backend logs in Terminal 1
- [ ] Watch frontend logs in Terminal 2
- [ ] Open browser DevTools (F12) for frontend logs
- [ ] Check WebSocket messages in browser

### After Cloud Deployment

- [ ] Access Render/Railway dashboard daily for first week
- [ ] Check for errors in deployment logs
- [ ] Monitor app health via health endpoint
- [ ] Set up alerts (optional):
  - [ ] Render: Setup notifications
  - [ ] Railway: Setup alerts
  - [ ] Custom: Use Pingdom or UptimeRobot

## ✅ Next Steps & Maintenance

### Day 1
- [ ] Everything deployed and working
- [ ] Run a few test research queries
- [ ] Verify all features work
- [ ] Share with team/collaborators

### Week 1
- [ ] Monitor app stability
- [ ] Check logs for errors
- [ ] Get user feedback
- [ ] Test edge cases

### Ongoing
- [ ] Keep dependencies updated
  ```bash
  pip install --upgrade -r requirements.txt
  npm update
  ```
- [ ] Monitor GitHub for security updates
- [ ] Test new features locally before deploying
- [ ] Maintain documentation as code changes

## ✅ Troubleshooting Quick Links

If you encounter issues:

- **Backend won't start**: See "Backend Setup" in QUICK_REFERENCE.md
- **Frontend can't reach backend**: See "Troubleshooting" in API.md
- **Deploy fails**: See "Troubleshooting" in DEPLOYMENT.md
- **Tests failing**: See "Testing" in QUICK_REFERENCE.md
- **WebSocket issues**: See "WebSocket" in DEPLOYMENT.md

## ✅ Final Verification

Before considering setup complete:

- [ ] ✅ Local development works perfectly
- [ ] ✅ All tests pass
- [ ] ✅ GitHub repo created and pushed
- [ ] ✅ Cloud app deployed and accessible
- [ ] ✅ Health endpoints respond
- [ ] ✅ Research queries work end-to-end
- [ ] ✅ Results download works
- [ ] ✅ API keys secure and working
- [ ] ✅ Team has access documentation
- [ ] ✅ Ready for production use

## 🎉 Setup Complete!

Your PRISMA Deep Research Agent is now:
- ✅ Running locally
- ✅ Tested and validated
- ✅ On GitHub
- ✅ Deployed to the cloud
- ✅ Ready for production use

### Quick Links

- **Local App**: http://localhost:3000
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **GitHub Repo**: https://github.com/YOUR_USERNAME/prisma-research-agent
- **Cloud App**: https://prisma-research-agent.onrender.com (or Railway URL)

### Support

- 📖 Documentation: See README.md, DEPLOYMENT.md, etc.
- 🐛 Issues: GitHub Issues
- 💬 Questions: GitHub Discussions
- 🔒 Security: security@prisma.local

---

**Happy researching! 🚀📚**

Last Updated: 2024-01-01
