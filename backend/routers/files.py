import re
from fastapi import APIRouter, HTTPException
from starlette.responses import FileResponse
import os
import logging

from backend.config import Settings

router = APIRouter()
logger = logging.getLogger(__name__)
settings = Settings()

_SAFE_TASK_ID = re.compile(r"^[A-Za-z0-9_\-]+$")

def _resolve_output_dir(task_id: str) -> str:
    """task_id is attacker-controlled (comes straight off the URL), and it's used
    as a path component, so reject anything that isn't a plain token before it
    ever reaches os.path.join."""
    if not _SAFE_TASK_ID.match(task_id):
        raise HTTPException(status_code=400, detail="Invalid task_id")
    return os.path.join(settings.OUTPUT_DIR, task_id)

@router.get("/files/download/{task_id}")
async def download_results(task_id: str):
    """Download research results as ZIP"""
    output_dir = _resolve_output_dir(task_id)
    zip_path = os.path.join(output_dir, "results.zip")

    if not os.path.exists(zip_path):
        raise HTTPException(status_code=404, detail="Results not ready yet")

    return FileResponse(
        path=zip_path,
        media_type="application/zip",
        filename=f"research_results_{task_id}.zip"
    )

@router.get("/files/status/{task_id}")
async def check_file_status(task_id: str):
    """Check if files are ready for download"""
    output_dir = _resolve_output_dir(task_id)
    zip_path = os.path.join(output_dir, "results.zip")
    return {
        "task_id": task_id,
        "ready": os.path.exists(zip_path)
    }
