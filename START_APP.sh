#!/bin/bash

# PRISMA Deep Research Agent - Application Startup Script

echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║   PRISMA Deep Research Agent - Application Startup             ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 not found. Please install Python 3.11+"
    exit 1
fi

# Create venv if not exists
if [ ! -d venv ]; then
    echo "Creating Python virtual environment..."
    python3 -m venv venv
    if [ $? -ne 0 ]; then
        echo "❌ Error: Failed to create virtual environment"
        exit 1
    fi
fi

# Activate venv
echo "Activating Python environment..."
source venv/bin/activate

# Install Python dependencies
echo "Checking Python dependencies..."
pip freeze 2>/dev/null | grep -q fastapi
if [ $? -ne 0 ]; then
    echo "Installing Python dependencies..."
    pip install -q -r requirements.txt
    if [ $? -ne 0 ]; then
        echo "❌ Error: Failed to install Python dependencies"
        exit 1
    fi
fi

# Install Node dependencies
echo "Checking Node.js dependencies..."
if [ ! -d "frontend/node_modules" ]; then
    echo "Installing Node.js dependencies..."
    cd frontend
    npm install --legacy-peer-deps --quiet
    if [ $? -ne 0 ]; then
        echo "❌ Error: Failed to install Node.js dependencies"
        cd ..
        exit 1
    fi
    cd ..
fi

echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║          All dependencies installed successfully!               ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Copy environment file
if [ ! -f .env ]; then
    echo "Creating .env file from template..."
    cp .env.example .env
    echo "Note: Update .env with your settings if needed"
fi

echo ""
echo -e "${BLUE}Starting PRISMA Deep Research Agent...${NC}"
echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                  Choose Startup Option                         ║"
echo "║                                                                ║"
echo "║  1. Run Backend Only (API at http://localhost:8000)           ║"
echo "║  2. Run Frontend Only (UI at http://localhost:3000)           ║"
echo "║  3. Run Both in tmux (Recommended)                            ║"
echo "║  4. Exit                                                       ║"
echo "║                                                                ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

read -p "Enter your choice (1-4): " choice

case $choice in
    1)
        echo ""
        echo -e "${GREEN}Starting Backend (FastAPI)...${NC}"
        echo ""
        echo "✓ Backend running at: http://localhost:8000"
        echo "✓ API Docs at: http://localhost:8000/docs"
        echo ""
        echo "Press Ctrl+C to stop"
        echo ""
        python -m uvicorn backend.main:app --reload --port 8000
        ;;
    2)
        echo ""
        echo -e "${GREEN}Starting Frontend (Next.js)...${NC}"
        echo ""
        echo "✓ Frontend running at: http://localhost:3000"
        echo "✓ Note: Backend must be running separately"
        echo ""
        echo "Press Ctrl+C to stop"
        echo ""
        cd frontend
        npm run dev
        cd ..
        ;;
    3)
        echo ""
        echo -e "${GREEN}Starting both Backend and Frontend...${NC}"
        echo ""
        echo "✓ Backend will run at: http://localhost:8000"
        echo "✓ Frontend will run at: http://localhost:3000"
        echo "✓ API Docs at: http://localhost:8000/docs"
        echo ""

        # Check if tmux is available
        if ! command -v tmux &> /dev/null; then
            echo "⚠️  tmux not found. Please run in separate terminals:"
            echo ""
            echo "Terminal 1:"
            echo "  source venv/bin/activate"
            echo "  python -m uvicorn backend.main:app --reload --port 8000"
            echo ""
            echo "Terminal 2:"
            echo "  cd frontend && npm run dev"
            echo ""
        else
            # Create tmux session
            tmux new-session -d -s prisma
            tmux send-keys -t prisma "source venv/bin/activate && python -m uvicorn backend.main:app --reload --port 8000" Enter
            sleep 2
            tmux new-window -t prisma
            tmux send-keys -t prisma "cd frontend && npm run dev" Enter
            tmux attach -t prisma
        fi
        ;;
    4)
        echo "Exiting..."
        exit 0
        ;;
    *)
        echo "❌ Invalid choice. Please run the script again."
        exit 1
        ;;
esac
