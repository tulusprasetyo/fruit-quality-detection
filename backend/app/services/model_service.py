"""
Model service for fruit quality detection.
Integrates with Roboflow Workflow API for real inference.
Provides async-compatible interface with retry logic, timeout handling, and fallback.
"""

import logging
import asyncio
import httpx
import time
from fastapi import UploadFile, HTTPException
from app.schemas.prediction import PredictionData
from app.config import get_settings
from app.utils.retry import retry_with_backoff

logger = logging.getLogger(__name__)


class ModelService:
    """
    Service for running inference on fruit images.
    Uses Roboflow Workflow API (serverless) for detection and classification.
    
    Features:
    - Exponential backoff retry logic (3 attempts by default)
    - Extended timeout handling (read timeout for long-running inference)
    - Fallback to dummy results when FALLBACK_ON_FAILURE=true
    - Comprehensive logging (without API keys)
    """

    def __init__(self):
        """Initialize model service with Roboflow credentials and timeout config."""
        self.settings = get_settings()
        
        # Roboflow Workflow Configuration
        self.api_key = self.settings.ROBOFLOW_API_KEY
        self.workspace = self.settings.ROBOFLOW_WORKSPACE
        self.workflow_name = self.settings.ROBOFLOW_WORKFLOW_NAME
        self.use_workflow = self.settings.USE_ROBOFLOW_WORKFLOW
        
        # Build Workflow API URL
        base_url = self.settings.ROBOFLOW_WORKFLOW_URL
        if "{workspace}" in base_url and "{workflow}" in base_url:
            self.workflow_url = base_url.format(
                workspace=self.workspace,
                workflow=self.workflow_name
            )
        else:
            self.workflow_url = (
                f"https://detect.roboflow.com/workflows/{self.workspace}/{self.workflow_name}"
            )
        
        # Retry & Timeout Configuration
        self.max_retries = self.settings.MAX_RETRIES
        self.retry_base_delay = self.settings.RETRY_BASE_DELAY
        self.fallback_on_failure = self.settings.FALLBACK_ON_FAILURE
        
        # HTTP Timeout Configuration (in seconds)
        self.http_timeout = httpx.Timeout(
            connect=self.settings.HTTP_CONNECT_TIMEOUT,
            read=self.settings.HTTP_READ_TIMEOUT,
            write=self.settings.HTTP_WRITE_TIMEOUT,
            pool=self.settings.HTTP_POOL_TIMEOUT,
        )
        
        logger.info(
            f"ModelService initialized | "
            f"USE_ROBOFLOW_WORKFLOW={self.use_workflow} | "
            f"Workspace={self.workspace} | "
            f"Workflow={self.workflow_name} | "
            f"MAX_RETRIES={self.max_retries} | "
            f"FALLBACK_ON_FAILURE={self.fallback_on_failure} | "
            f"HTTP_READ_TIMEOUT={self.settings.HTTP_READ_TIMEOUT}s"
        )

    async def predict_image(self, file: UploadFile) -> PredictionData:
        """
        Run inference on uploaded image using Roboflow Workflow API.
        
        Implements retry logic with exponential backoff.
        Falls back to dummy result if FALLBACK_ON_FAILURE=true and all retries exhausted.

        Args:
            file: UploadFile containing image (JPEG, PNG, WebP)

        Returns:
            PredictionData: Detection results with fruit type, quality, and confidence

        Raises:
            HTTPException: If API call fails and fallback is disabled
        """
        try:
            # Log file info
            logger.info(f"Processing image: {file.filename}, size: {file.size} bytes")

            # Check if Roboflow Workflow is enabled
            if not self.use_workflow:
                logger.warning("USE_ROBOFLOW_WORKFLOW=false, using dummy inference")
                return self._dummy_inference(used_fallback=False)

            # Read image bytes once (will reuse for retries)
            image_bytes = await file.read()
            logger.info(f"Read image bytes: {len(image_bytes)} bytes")

            # Call Roboflow Workflow API with retry logic
            try:
                result = await retry_with_backoff(
                    self._roboflow_workflow_inference,
                    max_retries=self.max_retries,
                    base_delay=self.retry_base_delay,
                    image_bytes=image_bytes,
                    filename=file.filename,
                )
                return result
                
            except Exception as e:
                # After all retries exhausted, check if fallback is enabled
                if self.fallback_on_failure:
                    logger.warning(
                        f"All inference attempts failed. Using fallback: {str(e)}"
                    )
                    return self._dummy_inference(used_fallback=True)
                else:
                    raise

        except HTTPException:
            raise
        except Exception as e:
            logger.error(f"Error during inference: {str(e)}", exc_info=True)
            raise HTTPException(status_code=502, detail=f"Inference failed: {str(e)}")

    async def _roboflow_workflow_inference(
        self, image_bytes: bytes, filename: str = "image"
    ) -> PredictionData:
        """
        Run inference using Roboflow Workflow API (serverless).
        
        This is the core method called by retry_with_backoff.
        
        POST https://detect.roboflow.com/workflows/{WORKSPACE}/{WORKFLOW_NAME}
        Body: multipart/form-data with field 'file'
        Query param: api_key

        Args:
            image_bytes: Raw image bytes
            filename: Original filename for logging

        Returns:
            PredictionData: Parsed detection + classification results

        Raises:
            HTTPException: If API call fails or response is invalid
        """
        # Validate API key
        if not self.api_key:
            logger.error("ROBOFLOW_API_KEY not set")
            raise HTTPException(
                status_code=500,
                detail="Roboflow API key missing. Set ROBOFLOW_API_KEY environment variable."
            )

        try:
            # Create HTTP client with configured timeouts
            async with httpx.AsyncClient(timeout=self.http_timeout) as client:
                logger.info(
                    f"Calling Roboflow Workflow: POST {self.workflow_url} "
                    f"| timeout={self.http_timeout.read}s"
                )
                start_time = time.time()
                
                # Make POST request with image
                response = await client.post(
                    self.workflow_url,
                    params={"api_key": "***MASKED***"},  # Don't log actual API key
                    files={"file": (filename, image_bytes, "image/jpeg")},
                )
                
                inference_duration = time.time() - start_time
                logger.info(
                    f"Roboflow inference completed | "
                    f"duration={inference_duration:.2f}s | "
                    f"status_code={response.status_code}"
                )

            # Check response status
            if response.status_code != 200:
                logger.error(
                    f"Roboflow API error | "
                    f"status_code={response.status_code} | "
                    f"response={response.text[:500]}"
                )
                
                # Map 5xx errors to 502 (Bad Gateway)
                if response.status_code >= 500:
                    raise HTTPException(
                        status_code=502,
                        detail=f"Roboflow service error ({response.status_code})"
                    )
                else:
                    raise HTTPException(
                        status_code=502,
                        detail=f"Roboflow Workflow failed ({response.status_code})"
                    )

            # Parse JSON response
            try:
                data = response.json()
                logger.info(f"Roboflow response received (preview): {str(data)[:200]}...")
            except Exception as e:
                logger.error(f"Failed to parse Roboflow response JSON: {str(e)}")
                raise HTTPException(
                    status_code=502,
                    detail="Invalid response from Roboflow Workflow"
                )

            # Parse predictions from Workflow output
            return self._parse_workflow_response(data)

        except httpx.ReadTimeout as e:
            logger.error(
                f"Roboflow inference timeout | "
                f"timeout={self.http_timeout.read}s | error={str(e)}"
            )
            raise HTTPException(
                status_code=504,
                detail="Inference timeout. Roboflow workflow membutuhkan waktu terlalu lama. "
                       "Silakan coba lagi dengan gambar berkualitas lebih baik atau resolusi lebih rendah."
            )
        except httpx.ConnectTimeout as e:
            logger.error(f"Roboflow connection timeout: {str(e)}")
            raise HTTPException(
                status_code=504,
                detail="Koneksi ke Roboflow timeout. Periksa koneksi internet Anda."
            )
        except httpx.ConnectError as e:
            logger.error(f"Connection error to Roboflow: {str(e)}")
            raise HTTPException(
                status_code=502,
                detail="Tidak dapat terhubung ke Roboflow API. Periksa koneksi internet."
            )
        except httpx.NetworkError as e:
            logger.error(f"Network error: {str(e)}")
            raise HTTPException(
                status_code=502,
                detail="Network error. Periksa koneksi internet Anda."
            )
        except HTTPException:
            raise
        except Exception as e:
            logger.error(f"Roboflow Workflow error: {str(e)}", exc_info=True)
            raise HTTPException(
                status_code=502,
                detail=f"Roboflow Workflow error: {str(e)}"
            )

    def _parse_workflow_response(self, data: dict) -> PredictionData:
        """
        Parse Roboflow Workflow API response and extract predictions.

        Workflow output format (Detect + Classify):
        {
            "predictions": [
                {
                    "class": "fresh_banana",
                    "confidence": 0.95,
                    "x": 100, "y": 100, "width": 50, "height": 50
                }
            ]
        }

        Args:
            data: JSON response from Roboflow Workflow API

        Returns:
            PredictionData: Mapped to fruit quality format
        """
        try:
            # Extract predictions from response
            predictions = data.get("predictions", [])
            
            # Handle empty predictions
            if not predictions or len(predictions) == 0:
                logger.warning("No predictions returned from Roboflow Workflow")
                return PredictionData(
                    fruit="Banana",
                    quality="Unknown",
                    confidence=0.0,
                    recommendation="Tidak terdeteksi / Model tidak yakin"
                )

            # Get the highest confidence prediction
            best_prediction = max(predictions, key=lambda x: x.get("confidence", 0))
            
            label = best_prediction.get("class", "").lower()
            confidence_decimal = best_prediction.get("confidence", 0)
            confidence_percent = round(confidence_decimal * 100, 2)
            
            logger.info(
                f"Best prediction: label='{label}' | confidence={confidence_percent}%"
            )

            # Map class label to fruit quality
            quality, recommendation = self._map_quality(label, confidence_percent)

            return PredictionData(
                fruit="Banana",  # Fixed to Banana per specification
                quality=quality,
                confidence=confidence_percent,
                recommendation=recommendation
            )

        except Exception as e:
            logger.error(f"Error parsing workflow response: {str(e)}", exc_info=True)
            raise HTTPException(
                status_code=502,
                detail=f"Failed to parse Roboflow response: {str(e)}"
            )

    def _map_quality(self, label: str, confidence: float) -> tuple:
        """
        Map Roboflow class label to fruit quality and recommendation.

        Label patterns (case-insensitive):
        - Contains 'fresh' or 'good' → Fresh
        - Contains 'overripe' or 'matang_berlebih' → Overripe
        - Contains 'rotten', 'bad', 'busuk' → Rotten
        - Default → Unknown

        Args:
            label: Class label from Roboflow (e.g., "fresh_banana")
            confidence: Confidence score (0-100)

        Returns:
            tuple: (quality: str, recommendation: str)
        """
        label_lower = label.lower().replace("_", " ")
        
        # Normalize label (remove common prefixes)
        clean_label = label_lower.replace("banana ", "").replace("fruit ", "")
        
        # Quality mapping
        if "fresh" in clean_label or "good" in clean_label or "segar" in clean_label:
            quality = "Fresh"
            recommendation = "Siap dijual dengan kualitas terbaik"
            
        elif "overripe" in clean_label or "matang" in clean_label or "terlalu matang" in clean_label:
            quality = "Overripe"
            recommendation = "Gunakan segera atau olah menjadi produk lain (e.g., jus)"
            
        elif "rotten" in clean_label or "bad" in clean_label or "busuk" in clean_label:
            quality = "Rotten"
            recommendation = "Pisahkan dan jangan jual - buang atau kompos"
            
        else:
            quality = "Unknown"
            recommendation = "Perlu pemeriksaan manual oleh quality control"
        
        # Adjust recommendation if confidence is low
        if confidence < 60:
            recommendation = f"[LOW CONFIDENCE] {recommendation} - Butuh verifikasi manual"
        
        return quality, recommendation

    def _dummy_inference(self, used_fallback: bool = False) -> PredictionData:
        """
        Generate dummy prediction for testing or fallback.

        Args:
            used_fallback: Whether this dummy result is a fallback from failed real inference

        Returns:
            PredictionData: Random but realistic prediction
        """
        import random
        
        QUALITY_OPTIONS = ["Fresh", "Overripe", "Rotten"]
        RECOMMENDATIONS = {
            "Fresh": "Siap dijual dengan kualitas terbaik",
            "Overripe": "Gunakan segera atau olah menjadi produk lain",
            "Rotten": "Pisahkan dan jangan jual - buang atau kompos"
        }
        
        quality = random.choice(QUALITY_OPTIONS)
        confidence = round(random.uniform(85.0, 99.9), 2)
        recommendation = RECOMMENDATIONS.get(quality, "Perlu pemeriksaan")
        
        if used_fallback:
            recommendation = f"[FALLBACK] {recommendation} - Harap verifikasi manual"
        
        log_level = "warning" if used_fallback else "info"
        logger_func = logger.warning if used_fallback else logger.info
        
        logger_func(
            f"{'FALLBACK' if used_fallback else 'DUMMY'} inference: "
            f"fruit=Banana, quality={quality}, confidence={confidence}"
        )
        
        return PredictionData(
            fruit="Banana",
            quality=quality,
            confidence=confidence,
            recommendation=recommendation
        )


# Global instance
model_service = ModelService()


async def get_model_service() -> ModelService:
    """
    Dependency injection for ModelService.
    FastAPI will inject this into endpoints that require it.
    """
    return model_service

