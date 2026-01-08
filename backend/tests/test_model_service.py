"""
Unit tests for ModelService with Roboflow API mocking using respx.
Tests retry logic, error handling, timeout, and fallback scenarios.
"""

import io
import pytest
import httpx
import respx
from PIL import Image
from fastapi import UploadFile
from app.services.model_service import ModelService
from app.config import Settings
from unittest.mock import patch, MagicMock, AsyncMock
from io import BytesIO


def create_test_image_bytes() -> bytes:
    """Create a simple test image as bytes."""
    img = Image.new("RGB", (100, 100), color="blue")
    img_bytes = BytesIO()
    img.save(img_bytes, format="JPEG")
    img_bytes.seek(0)
    return img_bytes.getvalue()


class MockUploadFile:
    """Mock UploadFile for testing."""
    
    def __init__(self, filename: str = "test.jpg", content_type: str = "image/jpeg"):
        self.filename = filename
        self.content_type = content_type
        self.size = len(create_test_image_bytes())
        self._bytes = create_test_image_bytes()
        self._position = 0
    
    async def read(self) -> bytes:
        """Read file bytes."""
        self._position = len(self._bytes)
        return self._bytes
    
    async def seek(self, position: int):
        """Seek to position."""
        self._position = position


class TestModelServiceRetryLogic:
    """Tests for retry logic and error handling in ModelService."""

    @pytest.mark.asyncio
    async def test_successful_roboflow_inference(self):
        """Test successful Roboflow API call without retries."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            # Configure mock settings
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 3
            settings.RETRY_BASE_DELAY = 0.1  # Short delay for testing
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            # Mock successful Roboflow response
            mock_response = {
                "predictions": [
                    {
                        "class": "fresh_banana",
                        "confidence": 0.95,
                        "x": 100,
                        "y": 100,
                        "width": 50,
                        "height": 50
                    }
                ]
            }
            
            with respx.mock:
                route = respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                ).mock(return_value=httpx.Response(200, json=mock_response))
                
                result = await service.predict_image(file)
                
                # Verify result
                assert result.fruit == "Banana"
                assert result.quality == "Fresh"
                assert result.confidence == 95.0
                assert "Siap dijual" in result.recommendation
                
                # Verify API was called exactly once (no retries)
                assert route.called
                assert len(route.calls) == 1

    @pytest.mark.asyncio
    async def test_roboflow_timeout_then_success(self):
        """Test retry behavior: timeout on first attempt, success on second."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 3
            settings.RETRY_BASE_DELAY = 0.01  # Very short for tests
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            mock_response = {
                "predictions": [
                    {"class": "fresh_banana", "confidence": 0.95}
                ]
            }
            
            with respx.mock:
                # First call: timeout, second call: success
                route = respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                )
                
                # Set up side effects: timeout on first, success on second
                responses = [
                    httpx.TimeoutException("read timeout"),
                    httpx.Response(200, json=mock_response)
                ]
                route.side_effect = responses
                
                result = await service.predict_image(file)
                
                # Verify result from successful retry
                assert result.fruit == "Banana"
                assert result.quality == "Fresh"
                
                # Verify retry occurred
                assert len(route.calls) == 2

    @pytest.mark.asyncio
    async def test_roboflow_500_error_then_success(self):
        """Test retry behavior: server error on first attempt, success on second."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 3
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            mock_response = {
                "predictions": [
                    {"class": "fresh_banana", "confidence": 0.95}
                ]
            }
            
            with respx.mock:
                route = respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                )
                
                # First call: 500 error, second call: success
                responses = [
                    httpx.Response(500, json={"error": "Internal Server Error"}),
                    httpx.Response(200, json=mock_response)
                ]
                route.side_effect = responses
                
                result = await service.predict_image(file)
                
                # Verify result from successful retry
                assert result.fruit == "Banana"
                assert result.quality == "Fresh"
                
                # Verify retry occurred
                assert len(route.calls) == 2

    @pytest.mark.asyncio
    async def test_roboflow_all_attempts_timeout_no_fallback(self):
        """Test all retries fail with timeouts, no fallback enabled."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 2  # Reduce retries for faster tests
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = False  # No fallback
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            with respx.mock:
                route = respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                )
                route.side_effect = httpx.TimeoutException("read timeout")
                
                with pytest.raises(Exception):  # Should raise HTTPException (504)
                    await service.predict_image(file)
                
                # Verify all retry attempts were made
                assert len(route.calls) == 2

    @pytest.mark.asyncio
    async def test_roboflow_all_attempts_fail_with_fallback(self):
        """Test all retries fail, fallback enabled returns dummy result."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 2
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = True  # Enable fallback
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            with respx.mock:
                route = respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                )
                route.side_effect = httpx.ReadTimeout("read timeout")
                
                result = await service.predict_image(file)
                
                # Should return a fallback dummy result
                assert result.fruit == "Banana"
                assert result.quality in ["Fresh", "Overripe", "Rotten"]
                assert result.confidence >= 0
                assert "[FALLBACK]" in result.recommendation

    @pytest.mark.asyncio
    async def test_roboflow_503_service_unavailable(self):
        """Test handling of 503 Service Unavailable response."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 1
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            with respx.mock:
                respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                ).mock(return_value=httpx.Response(503, json={"error": "Service Unavailable"}))
                
                with pytest.raises(Exception):  # Should raise HTTPException (502)
                    await service.predict_image(file)

    @pytest.mark.asyncio
    async def test_roboflow_connect_timeout(self):
        """Test handling of connection timeout."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 1
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            with respx.mock:
                route = respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                )
                route.side_effect = httpx.ConnectTimeout("connect timeout")
                
                with pytest.raises(Exception):  # Should raise HTTPException (504)
                    await service.predict_image(file)

    @pytest.mark.asyncio
    async def test_roboflow_network_error(self):
        """Test handling of network errors."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 1
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            with respx.mock:
                route = respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                )
                route.side_effect = httpx.NetworkError("network error")
                
                with pytest.raises(Exception):  # Should raise HTTPException (502)
                    await service.predict_image(file)

    @pytest.mark.asyncio
    async def test_parse_overripe_quality(self):
        """Test parsing of overripe quality from response."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 3
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            mock_response = {
                "predictions": [
                    {
                        "class": "overripe_banana",
                        "confidence": 0.88
                    }
                ]
            }
            
            with respx.mock:
                respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                ).mock(return_value=httpx.Response(200, json=mock_response))
                
                result = await service.predict_image(file)
                
                assert result.fruit == "Banana"
                assert result.quality == "Overripe"
                assert result.confidence == 88.0
                assert "segera" in result.recommendation.lower()

    @pytest.mark.asyncio
    async def test_parse_rotten_quality(self):
        """Test parsing of rotten quality from response."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = True
            settings.ROBOFLOW_API_KEY = "test-api-key"
            settings.ROBOFLOW_WORKSPACE = "test-workspace"
            settings.ROBOFLOW_WORKFLOW_NAME = "test-workflow"
            settings.MAX_RETRIES = 3
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            mock_response = {
                "predictions": [
                    {
                        "class": "rotten_banana",
                        "confidence": 0.92
                    }
                ]
            }
            
            with respx.mock:
                respx.post(
                    "https://detect.roboflow.com/workflows/test-workspace/test-workflow"
                ).mock(return_value=httpx.Response(200, json=mock_response))
                
                result = await service.predict_image(file)
                
                assert result.fruit == "Banana"
                assert result.quality == "Rotten"
                assert result.confidence == 92.0
                assert "jangan jual" in result.recommendation.lower()

    @pytest.mark.asyncio
    async def test_dummy_mode_inference(self):
        """Test dummy inference mode when USE_ROBOFLOW_WORKFLOW=false."""
        with patch("app.services.model_service.get_settings") as mock_settings:
            settings = Settings()
            settings.USE_ROBOFLOW_WORKFLOW = False  # Dummy mode
            settings.MAX_RETRIES = 3
            settings.RETRY_BASE_DELAY = 0.01
            settings.FALLBACK_ON_FAILURE = False
            
            mock_settings.return_value = settings
            
            service = ModelService()
            file = MockUploadFile()
            
            result = await service.predict_image(file)
            
            # Should return dummy prediction
            assert result.fruit == "Banana"
            assert result.quality in ["Fresh", "Overripe", "Rotten"]
            assert 85.0 <= result.confidence <= 100.0


class TestRetryUtility:
    """Tests for the retry utility function."""

    @pytest.mark.asyncio
    async def test_retry_succeeds_on_first_attempt(self):
        """Test successful execution on first attempt."""
        from app.utils.retry import retry_with_backoff
        
        call_count = 0
        
        async def mock_func():
            nonlocal call_count
            call_count += 1
            return "success"
        
        result = await retry_with_backoff(mock_func, max_retries=3, base_delay=0.01)
        
        assert result == "success"
        assert call_count == 1

    @pytest.mark.asyncio
    async def test_retry_succeeds_after_failures(self):
        """Test successful execution after retries."""
        from app.utils.retry import retry_with_backoff
        
        call_count = 0
        
        async def mock_func():
            nonlocal call_count
            call_count += 1
            if call_count < 3:
                raise ValueError("temp error")
            return "success"
        
        result = await retry_with_backoff(mock_func, max_retries=3, base_delay=0.01)
        
        assert result == "success"
        assert call_count == 3

    @pytest.mark.asyncio
    async def test_retry_exhausts_attempts(self):
        """Test that retries are exhausted and exception is raised."""
        from app.utils.retry import retry_with_backoff
        
        call_count = 0
        
        async def mock_func():
            nonlocal call_count
            call_count += 1
            raise ValueError("persistent error")
        
        with pytest.raises(ValueError):
            await retry_with_backoff(mock_func, max_retries=2, base_delay=0.01)
        
        assert call_count == 2
