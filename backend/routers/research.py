from fastapi import APIRouter, Header, HTTPException, BackgroundTasks
from typing import Optional, Dict, Any
import logging
import json
import os
import re
import uuid
import zipfile
from datetime import datetime, timezone

from backend.config import Settings
from backend.services.literature_engine import (
    PrismaLiteratureEngine, ResearchQuery, ResearchResult, contains_cjk, extract_year_constraint
)
from backend.services.websocket_manager import manager

router = APIRouter()
logger = logging.getLogger(__name__)

settings = Settings()
engine = PrismaLiteratureEngine()

@router.post("/research/start")
async def start_research(
    query: ResearchQuery,
    background_tasks: BackgroundTasks,
    x_api_keys: Optional[str] = Header(None)
):
    """
    Start a research task with BYOK API keys

    API keys should be passed in X-API-Keys header as JSON:
    {"openai": "sk-...", "tavily": "tvly-...", "deepseek": "sk-...", "anthropic": "sk-ant-..."}
    """
    api_keys = {}
    if x_api_keys:
        try:
            api_keys = json.loads(x_api_keys)
        except json.JSONDecodeError:
            raise HTTPException(status_code=400, detail="Invalid API keys format")

    if not query.topic or not query.discipline:
        raise HTTPException(status_code=400, detail="Topic and discipline required")

    topic_slug = re.sub(r"[^A-Za-z0-9_\-]+", "_", query.topic.strip())[:30].strip("_") or "topic"
    task_id = f"research_{topic_slug}_{uuid.uuid4().hex[:8]}"
    background_tasks.add_task(
        run_research_pipeline,
        task_id=task_id,
        query=query,
        api_keys=api_keys
    )

    return {
        "task_id": task_id,
        "status": "started",
        "message": f"Research task initiated for '{query.topic}' in {query.discipline}"
    }

@router.get("/research/status/{task_id}")
async def get_research_status(task_id: str):
    """Get status of a research task"""
    return {
        "task_id": task_id,
        "status": "processing",
        "progress": "Searching literature sources..."
    }

@router.get("/research/results/{task_id}")
async def get_research_results(task_id: str):
    """Get results of a completed research task"""
    return {
        "task_id": task_id,
        "status": "processing",
        "papers": [],
        "summary": "Research task in progress - results will be available when complete",
        "metadata": {
            "total_papers": 0,
            "sources": ["OpenAlex", "PubMed", "arXiv", "CrossRef"]
        }
    }

async def run_research_pipeline(task_id: str, query: ResearchQuery, api_keys: Dict[str, Any]):
    """Background task: Execute complete research pipeline"""
    output_dir = os.path.join(settings.OUTPUT_DIR, task_id)
    try:
        os.makedirs(output_dir, exist_ok=True)

        await manager.broadcast(json.dumps({
            "task_id": task_id,
            "status": "started",
            "message": f"Starting research for: {query.topic}"
        }))

        # Phase 1: Literature Search
        # OpenAlex/PubMed/arXiv indexing and ranking are English-centric, so a
        # Chinese topic string returns ~0 results even when the underlying corpus
        # has relevant papers. Translate to an English keyword query first.
        search_topic = query.topic
        if contains_cjk(query.topic):
            await manager.broadcast(json.dumps({
                "task_id": task_id,
                "status": "searching",
                "message": "Translating topic to English search keywords..."
            }))
            search_topic = await engine.translate_to_english_keywords(
                query.topic, api_keys.get("deepseek", "")
            )
            await manager.broadcast(json.dumps({
                "task_id": task_id,
                "status": "searching",
                "message": f"Using English search query: {search_topic}"
            }))

        # Extract explicit year constraint from user's topic, or default to recent 5 years
        year_constraint = extract_year_constraint(query.topic)
        if year_constraint:
            await manager.broadcast(json.dumps({
                "task_id": task_id,
                "status": "searching",
                "message": f"Filtering papers published >= {year_constraint}"
            }))

        await manager.broadcast(json.dumps({
            "task_id": task_id,
            "status": "searching",
            "message": "Searching OpenAlex for relevant papers..."
        }))
        papers_openalex = await engine.search_openalex(
            search_topic, query.max_papers, focus_deep_models=True, year_from=year_constraint
        )

        await manager.broadcast(json.dumps({
            "task_id": task_id,
            "status": "searching",
            "message": f"Found {len(papers_openalex)} papers from OpenAlex"
        }))

        # Search PubMed if biomedical
        papers_pubmed = []
        if "bio" in query.discipline.lower() or "med" in query.discipline.lower():
            papers_pubmed = await engine.search_pubmed(
                search_topic, query.max_papers // 2, year_from=year_constraint
            )
            await manager.broadcast(json.dumps({
                "task_id": task_id,
                "status": "searching",
                "message": f"Found {len(papers_pubmed)} papers from PubMed"
            }))

        # Search arXiv if computer science
        papers_arxiv = []
        if "comp" in query.discipline.lower() or "ai" in query.discipline.lower():
            papers_arxiv = await engine.search_arxiv(
                search_topic, query.max_papers // 2, year_from=year_constraint
            )
            await manager.broadcast(json.dumps({
                "task_id": task_id,
                "status": "searching",
                "message": f"Found {len(papers_arxiv)} papers from arXiv"
            }))

        # Optional: Search Tavily if API key provided (no year filter - general web search)
        papers_tavily = []
        if api_keys.get("tavily"):
            papers_tavily = await engine.search_tavily(search_topic, api_keys["tavily"])
            await manager.broadcast(json.dumps({
                "task_id": task_id,
                "status": "searching",
                "message": f"Found {len(papers_tavily)} papers from Tavily"
            }))

        all_papers = papers_openalex + papers_pubmed + papers_arxiv + papers_tavily

        # Phase 2: Analysis & Synthesis (real LLM call, BYOK key from the request)
        await manager.broadcast(json.dumps({
            "task_id": task_id,
            "status": "analyzing",
            "message": f"Analyzing {len(all_papers)} papers with LLM..."
        }))

        analysis = await engine.generate_analysis(
            topic=query.topic,
            discipline=query.discipline,
            papers=all_papers,
            deepseek_key=api_keys.get("deepseek", "")
        )

        # Phase 3: Report Generation - write real output files and zip them
        await manager.broadcast(json.dumps({
            "task_id": task_id,
            "status": "generating",
            "message": "Writing research report, papers.json and generated_code.py..."
        }))

        papers_path = os.path.join(output_dir, "papers.json")
        with open(papers_path, "w", encoding="utf-8") as f:
            json.dump(all_papers, f, ensure_ascii=False, indent=2)

        summary_path = os.path.join(output_dir, "summary.md")
        with open(summary_path, "w", encoding="utf-8") as f:
            f.write(f"# PRISMA Literature Review: {query.topic}\n\n")
            f.write(f"Discipline: {query.discipline}\n")
            f.write(f"Generated: {datetime.now(timezone.utc).isoformat()}\n")
            f.write(f"Total papers: {len(all_papers)}\n\n")
            f.write(analysis["summary"])

        code_path = os.path.join(output_dir, "generated_code.py")
        with open(code_path, "w", encoding="utf-8") as f:
            f.write(analysis["generated_code"] or "# No code generated (no API key provided)\n")

        zip_path = os.path.join(output_dir, "results.zip")
        with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
            zf.write(papers_path, arcname="papers.json")
            zf.write(summary_path, arcname="summary.md")
            zf.write(code_path, arcname="generated_code.py")

        # Phase 4: Complete
        await manager.broadcast(json.dumps({
            "task_id": task_id,
            "status": "completed",
            "message": "Research complete! Download your report.",
            "results": {
                "total_papers": len(all_papers),
                "summary": analysis["summary"],
                "sources": {
                    "openalex": len(papers_openalex),
                    "pubmed": len(papers_pubmed),
                    "arxiv": len(papers_arxiv),
                    "tavily": len(papers_tavily)
                }
            }
        }))

    except Exception as e:
        logger.error(f"Research pipeline error: {e}")
        await manager.broadcast(json.dumps({
            "task_id": task_id,
            "status": "error",
            "message": f"Research failed: {str(e)}"
        }))
