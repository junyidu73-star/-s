# Multi-stage build for PRISMA Deep Research Agent

# Stage 1: Backend builder
FROM python:3.11-slim as backend-builder

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy backend requirements
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Stage 2: Runtime environment
FROM python:3.11-slim

WORKDIR /app

# Install runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy Python packages from builder
COPY --from=backend-builder /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages
COPY --from=backend-builder /usr/local/bin /usr/local/bin

# Copy application code
COPY backend/ ./backend/
COPY frontend/dist/ ./frontend/dist/ 2>/dev/null || true

# Create necessary directories
RUN mkdir -p /app/outputs /app/logs /app/data

# Cloud platforms (Render, Zeabur, Railway, etc.) inject the port to bind via
# $PORT and it varies per deploy, so it can't be hardcoded here.
ENV PORT=8000
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:${PORT}/api/health || exit 1

# Shell form so ${PORT} is expanded at container start, not build time
CMD uvicorn backend.main:app --host 0.0.0.0 --port ${PORT}
