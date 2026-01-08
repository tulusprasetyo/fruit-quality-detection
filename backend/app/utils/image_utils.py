"""
Utility functions for image processing and validation.
"""

from fastapi import UploadFile
from PIL import Image
from io import BytesIO
import logging
from typing import Tuple

logger = logging.getLogger(__name__)


async def validate_image_file(
    file: UploadFile, max_size_bytes: int, allowed_types: list
) -> Tuple[bool, str]:
    """
    Validate uploaded image file.

    Args:
        file: UploadFile from FastAPI
        max_size_bytes: Maximum allowed file size in bytes
        allowed_types: List of allowed MIME types (e.g., ['image/jpeg', 'image/png'])

    Returns:
        Tuple[bool, str]: (is_valid, error_message)
    """
    # Check file type
    if file.content_type not in allowed_types:
        error_msg = f"File type '{file.content_type}' not allowed. Allowed types: {', '.join(allowed_types)}"
        logger.warning(error_msg)
        return False, error_msg

    # Check file size
    contents = await file.read()
    file_size = len(contents)

    if file_size > max_size_bytes:
        max_mb = max_size_bytes / (1024 * 1024)
        error_msg = f"File size {file_size} bytes exceeds limit ({max_mb}MB)"
        logger.warning(error_msg)
        return False, error_msg

    # Verify it's a valid image
    try:
        img = Image.open(BytesIO(contents))
        img.verify()
        return True, ""
    except Exception as e:
        error_msg = f"Invalid image file: {str(e)}"
        logger.error(error_msg)
        return False, error_msg


async def get_image_dimensions(file: UploadFile) -> Tuple[int, int]:
    """
    Get image dimensions (width, height).

    Args:
        file: UploadFile from FastAPI

    Returns:
        Tuple[int, int]: (width, height)
    """
    try:
        contents = await file.read()
        img = Image.open(BytesIO(contents))
        return img.size
    except Exception as e:
        logger.error(f"Failed to get image dimensions: {str(e)}")
        return 0, 0


def sanitize_filename(filename: str) -> str:
    """
    Sanitize filename to prevent directory traversal and invalid characters.

    Args:
        filename: Original filename

    Returns:
        str: Sanitized filename
    """
    import os
    import re

    # Remove path separators
    filename = os.path.basename(filename)
    # Remove special characters except dots, hyphens, and underscores
    filename = re.sub(r"[^\w\-\.]", "", filename)
    return filename
