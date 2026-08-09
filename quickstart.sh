#!/bin/bash

# PRISMA Deep Research Agent - Quick Start Script
# Run this to set up and start the application

set -e

echo "╔════════════════════════════════════════════════╗"
echo "║  PRISMA Deep Research Agent - Quick Start      ║"
echo "╚════════════════════════════════════════════════╝"
echo ""

# Check Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 not found. Please install Python 3.11+"
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
echo "✓ Python $PYTHON_VERSION"

# Check Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js not found. Please install Node.js 18+"
    exit 1
fi

NODE_VERSION=$(node --version)
echo "✓ Node.js $NODE_VERSION"

# Create virtual environment
if [ ! -d venv ]; then
    echo ""
    echo "→ Creating Python virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
echo "→ Activating virtual environment..."
source venv/bin/activate

# Install Python dependencies
echo "→ Installing Python dependencies..."
pip install --upgrade pip setuptools wheel > /dev/null 2>&1
pip install -r requirements.txt > /dev/null 2>&1
echo "✓ Python dependencies installed"

# Install frontend dependencies
echo "→ Installing Node.js dependencies..."
cd frontend
npm install --silent > /dev/null 2>&1
echo "✓ Node.js dependencies installed"
cd ..

# Create directories
mkdir -p backend/tests
mkdir -p outputs
mkdir -p data
mkdir -p logs

# Copy environment file if not exists
if [ ! -f .env ]; then
    cp .env.example .env
    echo "✓ Created .env file (update with your settings)"
fi

echo ""
echo "╔════════════════════════════════════════════════╗"
echo "║          Setup Complete!                       ║"
echo "╚════════════════════════════════════════════════╝"
echo ""
echo "Start development servers:"
echo ""
echo "Terminal 1 (Backend):"
echo "  source venv/bin/activate"
echo "  python -m uvicorn backend.main:app --reload"
echo ""
echo "Terminal 2 (Frontend):"
echo "  cd frontend && npm run dev"
echo ""
echo "Access: http://localhost:3000"
echo ""
echo "Or use Docker:"
echo "  docker-compose up -d"
echo ""
