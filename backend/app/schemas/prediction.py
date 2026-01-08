"""
Pydantic schemas for API request/response validation.
"""

from pydantic import BaseModel, Field, ConfigDict
from typing import Optional


class PredictionData(BaseModel):
    """Response data for detection prediction."""

    model_config = ConfigDict(
        json_schema_extra={
            "example": {
                "fruit": "Banana",
                "quality": "Fresh",
                "confidence": 96.4,
                "recommendation": "Siap dijual",
            }
        }
    )

    fruit: str = Field(..., description="Type of fruit detected (e.g., 'Banana', 'Apple')")
    quality: str = Field(..., description="Quality status (Fresh, Overripe, Rotten, Defective)")
    confidence: float = Field(..., ge=0.0, le=100.0, description="Confidence score (0-100)")
    recommendation: str = Field(..., description="Recommendation action (e.g., 'Siap dijual')")


class DetectResponse(BaseModel):
    """Standard API response for detection endpoint."""

    model_config = ConfigDict(
        json_schema_extra={
            "example": {
                "status": "success",
                "data": {
                    "fruit": "Banana",
                    "quality": "Fresh",
                    "confidence": 96.4,
                    "recommendation": "Siap dijual",
                },
                "message": None,
            }
        }
    )

    status: str = Field(..., description="Response status (success or error)")
    data: Optional[PredictionData] = Field(None, description="Prediction data (null on error)")
    message: Optional[str] = Field(None, description="Error message (optional)")


class HealthResponse(BaseModel):
    """Response for health check endpoint."""

    status: str = Field(..., description="Service status")
    message: str = Field(..., description="Status message")
