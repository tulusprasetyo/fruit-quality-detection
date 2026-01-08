"""
Fruit quality detection API endpoint.
POST /api/detect for image upload and inference.
"""

import logging
from fastapi import APIRouter, UploadFile, File, HTTPException, Depends
from app.config import get_settings
from app.schemas.prediction import DetectResponse, PredictionData
from app.services.model_service import get_model_service, ModelService
from app.utils.image_utils import validate_image_file

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api", tags=["detection"])


@router.post("/detect", response_model=DetectResponse, status_code=200)
async def detect_fruit_quality(
    file: UploadFile = File(..., description="Image file (JPEG, PNG, or WebP)"),
    model_service: ModelService = Depends(get_model_service),
) -> DetectResponse:
    """
    Detect fruit quality from uploaded image.

    **Request:**
    - Multipart form-data with field `file` containing image (JPEG, PNG, or WebP)
    - Max file size: 5 MB

    **Response:**
    - HTTP 200: Success with fruit type, quality, confidence, and recommendation
    - HTTP 400: Invalid file or validation error
    - HTTP 413: File too large

    **Example curl:**
    ```bash
    curl -X POST "http://127.0.0.1:8000/api/detect" \\
         -F "file=@./sample_banana.jpg"
    ```

    **Response example:**
    ```json
    {
      "status": "success",
      "data": {
        "fruit": "Banana",
        "quality": "Fresh",
        "confidence": 96.4,
        "recommendation": "Siap dijual"
      },
      "message": null
    }
    ```
    """
    settings = get_settings()

    # Validate file
    if not file.filename:
        logger.warning("No filename provided")
        raise HTTPException(status_code=400, detail="No file provided")

    # Reset file position to start
    await file.seek(0)

    # Validate file type and size
    is_valid, error_msg = await validate_image_file(
        file, settings.MAX_UPLOAD_BYTES, settings.ALLOWED_FILE_TYPES
    )

    if not is_valid:
        logger.warning(f"File validation failed: {error_msg}")
        raise HTTPException(status_code=400, detail=error_msg)

    # Reset file position again before passing to model
    await file.seek(0)

    try:
        # Run inference
        logger.info(f"Starting inference for file: {file.filename}")
        prediction: PredictionData = await model_service.predict_image(file)

        logger.info(
            f"Inference successful: {prediction.fruit} - {prediction.quality} ({prediction.confidence}%)"
        )

        return DetectResponse(status="success", data=prediction, message=None)

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Inference failed: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Inference failed: {str(e)}")


@router.get("/health")
async def health_check() -> dict:
    """
    Health check endpoint.

    Returns:
        dict: Status and uptime information
    """
    return {"status": "ok", "message": "Fruit Quality Detection API is running"}
