# PRISMA Deep Research Agent - Deployment Guide

Complete guide for deploying the PRISMA Deep Research Agent to cloud platforms with zero server costs using BYOK architecture.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Local Development](#local-development)
3. [GitHub Repository Setup](#github-repository-setup)
4. [Cloud Deployment Options](#cloud-deployment-options)
   - [Render (Recommended - FREE)](#render-recommended---free)
   - [Railway](#railway)
   - [Streamlit Cloud](#streamlit-cloud)
   - [Docker (Self-Hosted VPS)](#docker-self-hosted-vps)
5. [BYOK API Key Management](#byok-api-key-management)
6. [CI/CD Pipeline](#cicd-pipeline)
7. [Monitoring & Logs](#monitoring--logs)
8. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required Software
- **Git** - https://git-scm.com/
- **GitHub CLI** (`gh`) - https://cli.github.com/
- **Python 3.11+** - https://www.python.org/
- **Node.js 18+** - https://nodejs.org/
- **Docker** (optional, for local containerization) - https://www.docker.com/

### Required Accounts
- **GitHub** - https://github.com/ (free account)
- **One Cloud Platform** (see options below)

---

## Local Development

### 1. Clone and Setup

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/prisma-research-agent.git
cd prisma-research-agent

# Create Python virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install Python dependencies
pip install -r requirements.txt

# Install Node.js dependencies
cd frontend
npm install
cd ..
```

### 2. Configure Environment

Create `.env` file in project root:

```env
ENVIRONMENT=development
DEBUG=true
LOG_LEVEL=debug
PORT=8000
CORS_ORIGINS=["http://localhost:3000","http://localhost:8000"]
```

### 3. Run Locally

#### Option A: Separate Terminals

```bash
# Terminal 1: Backend (FastAPI)
python -m uvicorn backend.main:app --reload --port 8000

# Terminal 2: Frontend (Next.js)
cd frontend
npm run dev
```

Visit: http://localhost:3000

#### Option B: Docker Compose

```bash
docker-compose up -d
```

Access:
- Frontend: http://localhost:3000
- Backend API: http://localhost:8000
- API Docs: http://localhost:8000/docs

---

## GitHub Repository Setup

### 1. Automated Setup (Recommended)

```bash
# Make script executable
chmod +x setup_github.sh

# Run setup script
./setup_github.sh
```

The script will:
- Initialize Git repository
- Create GitHub repository
- Push initial code
- (Optional) Set up branch protection
- Display next steps

### 2. Manual Setup

```bash
# Initialize Git
git init
git config user.name "Your Name"
git config user.email "your.email@example.com"

# Add files
git add .
git commit -m "Initial commit: PRISMA Deep Research Agent"

# Create GitHub repository via web
# Then add remote and push
git remote add origin https://github.com/YOUR_USERNAME/prisma-research-agent.git
git branch -M main
git push -u origin main
```

---

## Cloud Deployment Options

### Render (Recommended - FREE)

**Why Render?**
- ✅ Free tier: 750 hours/month (~continuous)
- ✅ Auto-deploys from GitHub
- ✅ Built-in SSL/HTTPS
- ✅ Zero config for Python
- ✅ Automatic restarts
- ✅ Log streaming

#### Step 1: Create Account

1. Go to https://render.com
2. Sign up with GitHub
3. Grant repository access

#### Step 2: Deploy Application

1. Dashboard → **New** → **Web Service**
2. **Connect** your `prisma-research-agent` repository
3. Configure:
   - **Name**: `prisma-research-agent`
   - **Environment**: `Python 3`
   - **Region**: Choose nearest to you
   - **Branch**: `main`
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `uvicorn backend.main:app --host 0.0.0.0 --port $PORT`
4. **Create Web Service**

#### Step 3: Environment Variables

In Render Dashboard:
1. Go to your service settings
2. **Environment** tab
3. Add variables:
   ```
   PYTHONUNBUFFERED=1
   ENVIRONMENT=production
   LOG_LEVEL=info
   CORS_ORIGINS=["https://your-render-domain.onrender.com"]
   ```

#### Step 4: Deploy Frontend (Optional)

For serving frontend:

1. New → **Static Site**
2. Connect same repository
3. Configure:
   - **Build Command**: `cd frontend && npm install && npm run build`
   - **Publish Directory**: `frontend/out` or `frontend/.next/standalone`
4. Link to backend via environment variable

**Your App**: `https://prisma-research-agent.onrender.com`

---

### Railway

**Why Railway?**
- ✅ Free tier: $5 credit/month
- ✅ Simple GitHub integration
- ✅ Auto-deploys on push
- ✅ Multiple services in one project
- ✅ Good for learning

#### Step 1: Create Account

1. Go to https://railway.app
2. Sign in with GitHub
3. Create new project

#### Step 2: Deploy

1. **Create** → **Deploy from GitHub repo**
2. Select `prisma-research-agent`
3. Railway auto-detects `railway.json`
4. Confirms deployment

#### Step 3: Configure

Environment variables are auto-set from `railway.json`. Add secrets:
1. Project → **Variables**
2. Add as needed

**Your App**: Railway assigns a domain automatically

---

### Streamlit Cloud (Simple Alternative)

For lighter testing, convert to Streamlit:

1. Create `streamlit_app.py`:
```python
import streamlit as st

st.set_page_config(page_title="PRISMA Agent", layout="wide")

st.title("🔬 PRISMA Deep Research Agent")

# API Settings
with st.expander("🔑 API Settings"):
    openai_key = st.text_input("OpenAI API Key", type="password")
    tavily_key = st.text_input("Tavily API Key", type="password")

# Query
topic = st.text_input("Research Topic")
discipline = st.selectbox("Discipline", [...])

if st.button("Start Research"):
    st.info("Starting research...")
```

2. Deploy:
   - Go to https://streamlit.io/cloud
   - Connect GitHub repo
   - Deploy `streamlit_app.py`

---

### Docker (Self-Hosted VPS)

For dedicated VPS (DigitalOcean, Linode, AWS EC2, etc.):

#### Step 1: SSH into VPS

```bash
ssh root@your-vps-ip
```

#### Step 2: Install Docker

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
```

#### Step 3: Clone and Deploy

```bash
git clone https://github.com/YOUR_USERNAME/prisma-research-agent.git
cd prisma-research-agent
docker-compose up -d
```

#### Step 4: Setup Reverse Proxy (Nginx)

```bash
apt update && apt install -y nginx

# Create nginx config
sudo tee /etc/nginx/sites-available/default > /dev/null <<EOF
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }

    location /api {
        proxy_pass http://localhost:8000;
        proxy_set_header Host \$host;
    }
}
EOF

sudo systemctl restart nginx
```

#### Step 5: Enable HTTPS (Let's Encrypt)

```bash
apt install -y certbot python3-certbot-nginx
certbot --nginx -d your-domain.com
```

**Your App**: `https://your-domain.com`

---

## BYOK API Key Management

### Frontend Setup

1. Click **API Settings** button
2. Enter your API keys:
   - **OpenAI API Key** (for LLM)
   - **Anthropic API Key** (for Claude)
   - **DeepSeek API Key** (alternative LLM)
   - **Tavily API Key** (web search)
   - **Serper API Key** (Google search)
3. Click **Save** (stored in browser `localStorage`)

### Security Notes

✅ **Keys never leave your browser** (except in request headers)
✅ **Keys never stored on server**
✅ **Clear browser data to remove keys**
✅ **Use Read-Only API keys** (if provider supports)

### Get Free/Low-Cost API Keys

| Service | Free Tier | Link |
|---------|-----------|------|
| OpenAI | $5 credit | https://platform.openai.com |
| Anthropic | $5 credit | https://console.anthropic.com |
| DeepSeek | Generous free | https://platform.deepseek.com |
| Tavily | 1000 queries/month | https://tavily.com |
| Serper | 100 queries/month | https://serper.dev |

---

## CI/CD Pipeline

### GitHub Actions Setup

The included `.github/workflows/deploy.yml` automatically:

1. **Tests** code on push/PR
2. **Builds** Docker image
3. **Deploys** to Render/Railway (if secrets configured)

### Configure Deployment Secrets

1. GitHub Repo → **Settings** → **Secrets and variables** → **Actions**
2. Add secrets:

```
RENDER_SERVICE_ID=srv_xxxxxx
RENDER_DEPLOY_KEY=rnd_xxxxxx
RAILWAY_TOKEN=xxxxxxxxxxxx
DOCKER_USERNAME=your-username
DOCKER_PASSWORD=your-password
```

### Get Secret Values

**Render:**
- Service ID: Settings → "Environment" → Copy Service ID
- Deploy Key: Settings → "Deploy Hook"

**Railway:**
- Token: Account → **Tokens** → Generate new token

---

## Monitoring & Logs

### Render Logs

```bash
# View live logs
# In Render Dashboard → Service → Logs
```

### Local Docker Logs

```bash
docker-compose logs -f backend
docker-compose logs -f frontend
```

### Check Service Health

```bash
curl https://your-app.onrender.com/api/health
```

Response:
```json
{
  "status": "healthy",
  "service": "PRISMA Deep Research Agent",
  "version": "1.0.0"
}
```

---

## Troubleshooting

### "Module not found" Error

```bash
# Reinstall dependencies
pip install --upgrade -r requirements.txt
```

### Frontend can't reach backend

Check CORS in `.env`:
```env
CORS_ORIGINS=["https://your-frontend-url"]
```

Also ensure `NEXT_PUBLIC_API_URL` is set:
```env
NEXT_PUBLIC_API_URL=https://your-api-url/api
```

### WebSocket connection fails

WebSocket requires special proxy config. For Nginx:

```nginx
location /ws/ {
    proxy_pass http://localhost:8000;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
}
```

### Out of Memory (Docker)

Limit container:
```yaml
services:
  backend:
    mem_limit: 512m
```

### Port already in use

```bash
# Find process using port 8000
lsof -i :8000

# Kill process
kill -9 <PID>
```

---

## Performance Optimization

### Enable Caching

```python
# backend/config.py
CACHE_TTL = 3600  # 1 hour
```

### Database Connection Pool

```python
# For production, use connection pooling
pool = asyncpg.create_pool(dsn, min_size=5, max_size=20)
```

### Frontend CDN

Deploy static assets to Cloudflare CDN:

```bash
cd frontend
npm run build
# Upload ./out to Cloudflare Pages
```

---

## Cost Analysis

| Service | Free Tier | Monthly Cost |
|---------|-----------|--------------|
| **Render** | 750 hrs | $0 (if < 750 hrs) |
| **Railway** | $5 credit | $0 (if < $5/mo) |
| **GitHub** | Unlimited | $0 |
| **OpenAI API** | $5 credit | Pay per use (~$0.01/1K tokens) |
| **Total** | **~$0** | **~$5-20** (optional APIs) |

---

## Next Steps

1. ✅ Run locally and test
2. ✅ Push to GitHub
3. ✅ Deploy to cloud platform
4. ✅ Add API keys via settings modal
5. ✅ Run first research query
6. ✅ Download results ZIP

---

## Support & Resources

- **Issues**: GitHub Issues → Report bug or feature request
- **Discussions**: GitHub Discussions → Ask questions
- **Docs**: See README.md for API reference
- **Cloud Platforms**:
  - Render Docs: https://render.com/docs
  - Railway Docs: https://docs.railway.app
  - Docker Docs: https://docs.docker.com

---

**Happy researching! 🚀**
