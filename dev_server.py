"""
Entry point for development server with hot reload
"""
import uvicorn
import os

if __name__ == "__main__":
    environment = os.getenv("ENVIRONMENT", "development")
    debug = environment != "production"

    uvicorn.run(
        "backend.main:app",
        host="0.0.0.0",
        port=int(os.getenv("PORT", 8000)),
        reload=debug,
        log_level=os.getenv("LOG_LEVEL", "info").lower(),
    )
