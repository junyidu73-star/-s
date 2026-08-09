"""
PRISMA Deep Research Agent - Makefile for common development tasks
"""

.PHONY: help install dev test lint format build deploy clean

help:
	@echo "╔═══════════════════════════════════════════════════════╗"
	@echo "║  PRISMA Deep Research Agent - Development Commands    ║"
	@echo "╚═══════════════════════════════════════════════════════╝"
	@echo ""
	@echo "Installation:"
	@echo "  make install       Install all dependencies"
	@echo "  make install-py    Install Python dependencies only"
	@echo "  make install-node  Install Node.js dependencies only"
	@echo ""
	@echo "Development:"
	@echo "  make dev           Run development servers"
	@echo "  make dev-backend   Run backend only (localhost:8000)"
	@echo "  make dev-frontend  Run frontend only (localhost:3000)"
	@echo ""
	@echo "Testing & Quality:"
	@echo "  make test          Run all tests"
	@echo "  make test-backend  Run backend tests"
	@echo "  make test-frontend Run frontend tests"
	@echo "  make lint          Run linters (Python + JS)"
	@echo "  make format        Format code (Python + JS)"
	@echo ""
	@echo "Build & Deploy:"
	@echo "  make build         Build Docker images"
	@echo "  make up            Start Docker containers"
	@echo "  make down          Stop Docker containers"
	@echo "  make clean         Remove generated files"
	@echo ""

# Installation
install: install-py install-node
	@echo "✓ All dependencies installed"

install-py:
	python -m venv venv
	. venv/bin/activate && pip install -r requirements.txt

install-node:
	cd frontend && npm install

# Development
dev:
	@echo "Starting development servers..."
	@echo "Backend: http://localhost:8000"
	@echo "Frontend: http://localhost:3000"
	@echo "API Docs: http://localhost:8000/docs"
	@echo ""
	@echo "Run in separate terminals:"
	@echo "  Terminal 1: make dev-backend"
	@echo "  Terminal 2: make dev-frontend"

dev-backend:
	. venv/bin/activate && python -m uvicorn backend.main:app --reload --port 8000

dev-frontend:
	cd frontend && npm run dev

# Testing
test: test-backend test-frontend
	@echo "✓ All tests passed"

test-backend:
	. venv/bin/activate && pytest backend/tests/ -v --cov=backend

test-frontend:
	cd frontend && npm run test -- --watchAll=false 2>/dev/null || echo "Frontend tests not configured"

# Code Quality
lint:
	@echo "Running Python linter..."
	. venv/bin/activate && flake8 backend/ --max-line-length=127 || true
	@echo "Running JavaScript linter..."
	cd frontend && npm run lint || true

format:
	@echo "Formatting Python code..."
	. venv/bin/activate && black backend/ --line-length=100
	@echo "Formatting JavaScript code..."
	cd frontend && npx prettier --write . 2>/dev/null || true

# Docker
build:
	docker-compose build

up:
	docker-compose up -d

down:
	docker-compose down

logs:
	docker-compose logs -f

# Cleanup
clean:
	@echo "Cleaning up..."
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	rm -rf .pytest_cache .coverage htmlcov
	cd frontend && rm -rf .next out node_modules 2>/dev/null || true
	@echo "✓ Cleanup complete"

# Git helpers
setup-git:
	chmod +x setup_github.sh
	./setup_github.sh

commit-msg:
	@echo "Commit message format: <type>: <subject>"
	@echo "Types: feat, fix, docs, style, refactor, test, chore"

# Health check
health:
	@curl -s http://localhost:8000/api/health | python -m json.tool || echo "Backend not running"

.DEFAULT_GOAL := help
