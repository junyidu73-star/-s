#!/bin/bash
cd "$(dirname "$0")"
source venv/Scripts/activate
python -m uvicorn backend.main:app --reload --port 8000
