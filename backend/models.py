"""
PRISMA Deep Research Agent - API Models and Request/Response schemas
"""
from pydantic import BaseModel, Field
from typing import Optional, Dict, Any, List
from enum import Enum

class DisciplineEnum(str, Enum):
    """Supported research disciplines"""
    COMPUTER_SCIENCE = "Computer Science"
    BIOMEDICAL = "Biomedical"
    PHYSICS = "Physics"
    CHEMISTRY = "Chemistry"
    ENGINEERING = "Engineering"
    MATHEMATICS = "Mathematics"
    MEDICINE = "Medicine"
    OTHER = "Other"

class DepthEnum(str, Enum):
    """Research depth levels"""
    QUICK = "quick"
    STANDARD = "standard"
    COMPREHENSIVE = "comprehensive"
    EXHAUSTIVE = "exhaustive"

class ResearchQueryRequest(BaseModel):
    """Research query request model"""
    topic: str = Field(..., min_length=1, max_length=500, description="Research topic")
    discipline: DisciplineEnum = Field(..., description="Research discipline")
    depth: DepthEnum = Field(default=DepthEnum.COMPREHENSIVE, description="Search depth")
    max_papers: int = Field(default=50, ge=1, le=500, description="Maximum papers to retrieve")

    class Config:
        json_schema_extra = {
            "example": {
                "topic": "Machine Learning in Healthcare",
                "discipline": "Computer Science",
                "depth": "comprehensive",
                "max_papers": 50
            }
        }

class PaperModel(BaseModel):
    """Academic paper model"""
    title: str
    authors: List[str]
    year: int
    citations: int
    doi: Optional[str] = None
    url: str
    abstract: str
    source: str  # OpenAlex, PubMed, arXiv, etc.

class ResearchStatusResponse(BaseModel):
    """Research task status response"""
    task_id: str
    status: str  # started, searching, analyzing, generating, completed, error
    message: str
    progress: Optional[float] = None
    total_papers: Optional[int] = None

class ResearchResultsResponse(BaseModel):
    """Research results response"""
    task_id: str
    query: str
    papers: List[PaperModel]
    summary: str
    generated_code: str
    download_url: Optional[str] = None
    metadata: Dict[str, Any]

class HealthCheckResponse(BaseModel):
    """Health check response"""
    status: str
    service: str
    version: str
    timestamp: Optional[str] = None

class ApiKeyRequest(BaseModel):
    """API keys request (passed in headers)"""
    openai: Optional[str] = None
    anthropic: Optional[str] = None
    deepseek: Optional[str] = None
    tavily: Optional[str] = None
    serper: Optional[str] = None

    class Config:
        json_schema_extra = {
            "description": "API keys are passed via X-API-Keys header as JSON",
            "example": {
                "openai": "sk-...",
                "tavily": "tvly-...",
                "anthropic": "sk-ant-..."
            }
        }

class ErrorResponse(BaseModel):
    """Error response model"""
    detail: str
    error_code: Optional[str] = None
    timestamp: Optional[str] = None
