"""
Unified API configuration helper.
Reads API settings from environment variables to support flexible deployment:
- Local Ollama instance
- Official DeepSeek cloud
- Custom API endpoints

Environment Variables:
- API_BASE_URL: Base URL for the LLM API (default: https://api.deepseek.com/v1)
- API_KEY: API key for authentication (default: empty, user provides via BYOK)
- MODEL_NAME: Model identifier (default: deepseek-chat)
"""
import os
from typing import Dict, Any


def get_api_config() -> Dict[str, Any]:
    """
    Get API configuration from environment variables.

    Returns:
        dict: Configuration with keys: base_url, api_key, model

    Examples:
        # Official DeepSeek cloud (default)
        API_BASE_URL=https://api.deepseek.com/v1
        MODEL_NAME=deepseek-chat

        # Local Ollama
        API_BASE_URL=http://localhost:11434/v1
        MODEL_NAME=llama2

        # Custom endpoint
        API_BASE_URL=https://your-proxy.com/v1
        MODEL_NAME=custom-model
    """
    return {
        "base_url": os.getenv("API_BASE_URL", "https://api.deepseek.com/v1"),
        "api_key": os.getenv("API_KEY", ""),  # Empty by default (BYOK from frontend)
        "model": os.getenv("MODEL_NAME", "deepseek-chat")
    }
