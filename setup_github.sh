#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  PRISMA Deep Research Agent - GitHub Setup  ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════╝${NC}"
echo ""

# Check for git
if ! command -v git &> /dev/null; then
    echo -e "${RED}✗ Git is not installed. Please install Git first.${NC}"
    exit 1
fi

# Check for GitHub CLI
if ! command -v gh &> /dev/null; then
    echo -e "${RED}✗ GitHub CLI is not installed.${NC}"
    echo -e "${YELLOW}Install from: https://cli.github.com/${NC}"
    exit 1
fi

# Check GitHub authentication
if ! gh auth status &> /dev/null; then
    echo -e "${YELLOW}→ Authenticating with GitHub...${NC}"
    gh auth login
fi

# Get repository name
read -p "$(echo -e ${YELLOW}→${NC} Enter repository name (default: prisma-research-agent): " repo_name
repo_name=${repo_name:-prisma-research-agent}

# Get GitHub username
github_user=$(gh api user -q '.login')
echo -e "${GREEN}✓ GitHub user: ${github_user}${NC}"

# Initialize git repository if needed
if [ ! -d .git ]; then
    echo -e "${YELLOW}→ Initializing local Git repository...${NC}"
    git init
    git config user.email "researcher@prisma.local"
    git config user.name "PRISMA Researcher"
fi

# Add all files
echo -e "${YELLOW}→ Staging files...${NC}"
git add .

# Create initial commit
echo -e "${YELLOW}→ Creating initial commit...${NC}"
git commit -m "Initial commit: PRISMA Deep Research Agent

- Full-stack FastAPI + Next.js application
- BYOK API key management
- PRISMA literature engine integration
- Docker & cloud deployment configs
- GitHub Actions CI/CD pipeline"

# Create GitHub repository
echo -e "${YELLOW}→ Creating GitHub repository...${NC}"
if gh repo create "$repo_name" --public --source=. --remote=origin --push; then
    echo -e "${GREEN}✓ Repository created and code pushed!${NC}"
else
    echo -e "${RED}✗ Failed to create repository.${NC}"
    exit 1
fi

# Get repository URL
repo_url=$(gh repo view --json url -q '.url')
echo -e "${GREEN}✓ Repository URL: ${repo_url}${NC}"

# Create branch protection rules (optional)
read -p "$(echo -e ${YELLOW}→${NC} Set up branch protection for main? (y/n): " setup_protection
if [[ $setup_protection == "y" ]]; then
    echo -e "${YELLOW}→ Setting up branch protection...${NC}"
    gh api repos/$github_user/$repo_name/branches/main/protection \
        -f required_status_checks='{"strict":true,"contexts":["test","build"]}' \
        -f enforce_admins=true \
        -f required_pull_request_reviews='{"dismiss_stale_reviews":true,"require_code_owner_reviews":false,"required_approving_review_count":1}'
    echo -e "${GREEN}✓ Branch protection enabled${NC}"
fi

# Create GitHub Secrets for deployment (optional)
read -p "$(echo -e ${YELLOW}→${NC} Add deployment secrets? (y/n): " setup_secrets
if [[ $setup_secrets == "y" ]]; then
    echo -e "${YELLOW}→ You can add secrets via GitHub:${NC}"
    echo "  1. Go to: $repo_url/settings/secrets/actions"
    echo "  2. Add secrets (RENDER_DEPLOY_KEY, RAILWAY_TOKEN, DOCKER_USERNAME, etc.)"
    echo ""
fi

# Print next steps
echo ""
echo -e "${BLUE}╔══════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║          Next Steps                          ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}✓ GitHub repository created: ${YELLOW}${repo_url}${NC}"
echo ""
echo "1. Clone locally:"
echo -e "   ${YELLOW}git clone ${repo_url}${NC}"
echo ""
echo "2. Deploy to cloud (choose one):"
echo -e "   ${YELLOW}Option A - Render (FREE):${NC}"
echo "   • Go to https://render.com and sign in"
echo "   • New → Web Service"
echo "   • Connect GitHub repo"
echo "   • Select 'render.yaml' for auto-config"
echo ""
echo -e "   ${YELLOW}Option B - Railway (FREE tier):${NC}"
echo "   • Go to https://railway.app and sign in"
echo "   • Create new project from GitHub"
echo "   • Select this repository"
echo ""
echo -e "   ${YELLOW}Option C - Docker locally:${NC}"
echo "   • docker-compose up -d"
echo ""
echo "3. Configure CI/CD secrets:"
echo -e "   ${YELLOW}${repo_url}/settings/secrets/actions${NC}"
echo ""
echo -e "${YELLOW}Documentation: See DEPLOYMENT.md for detailed guides${NC}"
echo ""
