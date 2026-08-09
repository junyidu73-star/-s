from pydantic_settings import BaseSettings
from typing import List

class Settings(BaseSettings):
    # App
    ENVIRONMENT: str = "development"
    DEBUG: bool = False
    LOG_LEVEL: str = "info"
    PORT: int = 8000

    # CORS
    CORS_ORIGINS: List[str] = ["*"]

    # API Configuration (BYOK - users provide keys via frontend)
    # Note: The actual LLM API endpoint (DeepSeek cloud, local Ollama, custom)
    # is configured via environment variables in backend/api_config.py
    OPENAI_API_URL: str = "https://api.openai.com/v1"
    ANTHROPIC_API_URL: str = "https://api.anthropic.com/v1"

    # Literature APIs (BYOK - users provide keys)
    TAVILY_API_URL: str = "https://api.tavily.com"
    SERPER_API_URL: str = "https://google.serper.dev"

    # PRISMA Literature Sources (free/public)
    OPENALEX_API_URL: str = "https://api.openalex.org"
    PUBMED_API_URL: str = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils"
    CROSSREF_API_URL: str = "https://api.crossref.org"
    SEMANTIC_SCHOLAR_API_URL: str = "https://api.semanticscholar.org/v1"
    ARXIV_API_URL: str = "http://export.arxiv.org/api"

    # Paths (relative by default so this works locally, in Docker, and on
    # cloud platforms that run the app outside /app, e.g. Render's native
    # Python runtime uses /opt/render/project/src as the working directory)
    DATA_DIR: str = "./data"
    OUTPUT_DIR: str = "./outputs"
    LOGS_DIR: str = "./logs"

    # WebSocket
    MAX_CONNECTIONS: int = 100
    WEBSOCKET_TIMEOUT: int = 60

    class Config:
        env_file = ".env"
        case_sensitive = True
        extra = "ignore"
