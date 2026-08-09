"""
PRISMA Deep Research Agent - Backend tests
"""
import pytest
from fastapi.testclient import TestClient
from backend.main import app

client = TestClient(app)

def test_health_check():
    """Test health endpoint"""
    response = client.get("/api/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert "service" in data
    assert "version" in data

def test_health_live():
    """Test liveness probe"""
    response = client.get("/api/health/live")
    assert response.status_code == 200
    assert response.json()["status"] == "alive"

def test_health_ready():
    """Test readiness probe"""
    response = client.get("/api/health/ready")
    assert response.status_code == 200
    assert response.json()["status"] == "ready"

@pytest.mark.asyncio
async def test_research_start_missing_fields():
    """Test research endpoint with missing fields"""
    response = client.post(
        "/api/research/start",
        json={
            "topic": "",
            "discipline": ""
        }
    )
    assert response.status_code == 400

@pytest.mark.asyncio
async def test_research_start_valid():
    """Test research endpoint with valid input"""
    response = client.post(
        "/api/research/start",
        json={
            "topic": "Machine Learning",
            "discipline": "Computer Science",
            "api_keys": {}
        }
    )
    assert response.status_code == 200
    data = response.json()
    assert "task_id" in data
    assert data["status"] == "started"
