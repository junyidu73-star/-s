"""
PRISMA Deep Research Agent - Core package initialization
"""

__version__ = "1.0.0"
__author__ = "PRISMA Contributors"
__description__ = "Full-stack automated literature review with BYOK API management"

from backend.config import Settings
from backend.main import app

__all__ = ["Settings", "app"]
