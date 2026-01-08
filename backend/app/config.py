"""
Configuration module for FastAPI Fruit Quality Detection Backend.
Reads settings from environment variables using python-dotenv.
"""

from typing import List
from functools import lru_cache
import os
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()


class Settings:
    """Application settings loaded from environment variables."""

    # API Configuration
    API_PREFIX: str = "/api"
    API_TITLE: str = "Fruit Quality Detection API"
    API_VERSION: str = "1.0.0"

    # File Upload Configuration
    MAX_UPLOAD_MB: int = 5
    MAX_UPLOAD_BYTES: int = MAX_UPLOAD_MB * 1024 * 1024
    ALLOWED_FILE_TYPES: List[str] = ["image/jpeg", "image/png", "image/webp"]
    ALLOWED_EXTENSIONS: List[str] = [".jpg", ".jpeg", ".png", ".webp"]

    # CORS Configuration
    ALLOWED_ORIGINS: List[str] = [
        "http://localhost:3000",
        "http://localhost:8080",
        "http://10.0.2.2:8000",  # Android emulator
        "http://10.0.2.2:3000",
        "http://127.0.0.1:8000",
        "*",  # Allow all origins during development
    ]

    # Server Configuration
    HOST: str = os.getenv("HOST", "0.0.0.0")
    PORT: int = int(os.getenv("PORT", "8000"))
    RELOAD: bool = os.getenv("RELOAD", "true").lower() == "true"

    # Model Configuration
    ROBOFLOW_API_KEY: str = os.getenv("ROBOFLOW_API_KEY", "")
    ROBOFLOW_WORKSPACE: str = os.getenv("ROBOFLOW_WORKSPACE", "tulus-prasetyo-9nvot")
    ROBOFLOW_WORKFLOW_NAME: str = os.getenv("ROBOFLOW_WORKFLOW_NAME", "Detect and Classify")
    ROBOFLOW_WORKFLOW_URL: str = os.getenv(
        "ROBOFLOW_WORKFLOW_URL", 
        "https://detect.roboflow.com/workflows/{workspace}/{workflow}"
    )
    USE_ROBOFLOW_WORKFLOW: bool = os.getenv("USE_ROBOFLOW_WORKFLOW", "true").lower() == "true"
    MODEL_TYPE: str = os.getenv("MODEL_TYPE", "dummy")  # "dummy" or "roboflow"

    # Inference Configuration (Retry & Timeout)
    MAX_RETRIES: int = int(os.getenv("MAX_RETRIES", "3"))
    RETRY_BASE_DELAY: float = float(os.getenv("RETRY_BASE_DELAY", "1.0"))
    FALLBACK_ON_FAILURE: bool = os.getenv("FALLBACK_ON_FAILURE", "false").lower() == "true"
    SAVE_UPLOADS: bool = os.getenv("SAVE_UPLOADS", "false").lower() == "true"

    # HTTP Client Timeouts (in seconds)
    HTTP_CONNECT_TIMEOUT: float = float(os.getenv("HTTP_CONNECT_TIMEOUT", "10.0"))
    HTTP_READ_TIMEOUT: float = float(os.getenv("HTTP_READ_TIMEOUT", "60.0"))
    HTTP_WRITE_TIMEOUT: float = float(os.getenv("HTTP_WRITE_TIMEOUT", "10.0"))
    HTTP_POOL_TIMEOUT: float = float(os.getenv("HTTP_POOL_TIMEOUT", "10.0"))

    # Logging Configuration
    LOG_LEVEL: str = os.getenv("LOG_LEVEL", "info")


@lru_cache()
def get_settings() -> Settings:
    """
    Get application settings (cached).
    Uses @lru_cache to ensure only one Settings instance is created.
    """
    return Settings()
