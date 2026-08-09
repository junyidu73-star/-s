"""
PRISMA Literature Engine - Literature source integration tests
"""
import pytest
from backend.services.literature_engine import PrismaLiteratureEngine

@pytest.fixture
def engine():
    return PrismaLiteratureEngine()

@pytest.mark.asyncio
async def test_openalex_search(engine):
    """Test OpenAlex search (requires internet)"""
    results = await engine.search_openalex("machine learning", max_results=10)
    assert isinstance(results, list)
    if results:
        assert "title" in results[0]
        assert "authors" in results[0]
        assert "year" in results[0]

@pytest.mark.asyncio
async def test_arxiv_search(engine):
    """Test arXiv search (requires internet)"""
    results = await engine.search_arxiv("neural networks", max_results=5)
    assert isinstance(results, list)

@pytest.mark.asyncio
async def test_empty_query(engine):
    """Test search with empty query"""
    results = await engine.search_openalex("", max_results=10)
    assert isinstance(results, list)
