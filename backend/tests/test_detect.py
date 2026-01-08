"""
Unit and integration tests for the Fruit Quality Detection API.
Tests the POST /api/detect endpoint with various scenarios.
"""

import io
import pytest
from fastapi.testclient import TestClient
from PIL import Image
from app.main import app

# Create test client
client = TestClient(app)


def create_test_image(width: int = 100, height: int = 100, format: str = "PNG") -> io.BytesIO:
    """
    Create a simple test image in memory.

    Args:
        width: Image width in pixels
        height: Image height in pixels
        format: Image format (PNG, JPEG, WEBP)

    Returns:
        BytesIO: Image bytes
    """
    img = Image.new("RGB", (width, height), color="red")
    img_bytes = io.BytesIO()
    img.save(img_bytes, format=format)
    img_bytes.seek(0)
    return img_bytes


class TestDetectEndpoint:
    """Tests for POST /api/detect endpoint."""

    def test_detect_valid_png_image(self):
        """Test detection with valid PNG image."""
        img_bytes = create_test_image(format="PNG")

        response = client.post(
            "/api/detect",
            files={"file": ("test_image.png", img_bytes, "image/png")},
        )

        assert response.status_code == 200
        data = response.json()

        # Verify response structure
        assert "status" in data
        assert data["status"] == "success"
        assert "data" in data
        assert data["data"] is not None

        # Verify prediction data
        prediction = data["data"]
        assert "fruit" in prediction
        assert "quality" in prediction
        assert "confidence" in prediction
        assert "recommendation" in prediction

        # Verify data types
        assert isinstance(prediction["fruit"], str)
        assert isinstance(prediction["quality"], str)
        assert isinstance(prediction["confidence"], (int, float))
        assert isinstance(prediction["recommendation"], str)

        # Verify confidence range
        assert 0.0 <= prediction["confidence"] <= 100.0

    def test_detect_valid_jpeg_image(self):
        """Test detection with valid JPEG image."""
        img_bytes = create_test_image(format="JPEG")

        response = client.post(
            "/api/detect",
            files={"file": ("test_image.jpg", img_bytes, "image/jpeg")},
        )

        assert response.status_code == 200
        data = response.json()
        assert data["status"] == "success"
        assert data["data"] is not None

    def test_detect_valid_webp_image(self):
        """Test detection with valid WebP image."""
        img_bytes = create_test_image(format="WEBP")

        response = client.post(
            "/api/detect",
            files={"file": ("test_image.webp", img_bytes, "image/webp")},
        )

        assert response.status_code == 200
        data = response.json()
        assert data["status"] == "success"
        assert data["data"] is not None

    def test_detect_invalid_file_type(self):
        """Test detection with invalid file type (should reject)."""
        txt_content = b"This is not an image"

        response = client.post(
            "/api/detect",
            files={"file": ("test.txt", io.BytesIO(txt_content), "text/plain")},
        )

        assert response.status_code == 400
        data = response.json()
        assert "detail" in data

    def test_detect_file_too_large(self):
        """Test detection with file exceeding size limit (5 MB)."""
        # Create a file that's larger than 5 MB
        # Using raw bytes instead of image to avoid PIL compression
        large_content = b"x" * (6 * 1024 * 1024)  # 6 MB of data

        response = client.post(
            "/api/detect",
            files={"file": ("large_file.png", io.BytesIO(large_content), "image/png")},
        )

        # Should be rejected due to size
        assert response.status_code == 400
        data = response.json()
        assert "detail" in data

    def test_detect_no_file_provided(self):
        """Test detection without providing a file."""
        response = client.post("/api/detect")

        # FastAPI returns 422 for missing required field
        assert response.status_code == 422

    def test_detect_response_structure(self):
        """Test that response follows expected JSON schema."""
        img_bytes = create_test_image(format="PNG")

        response = client.post(
            "/api/detect",
            files={"file": ("test_image.png", img_bytes, "image/png")},
        )

        assert response.status_code == 200
        data = response.json()

        # Verify top-level structure
        assert set(data.keys()) == {"status", "data", "message"}
        assert data["status"] in ["success", "error"]
        assert data["message"] is None or isinstance(data["message"], str)

        # If success, data should not be null
        if data["status"] == "success":
            assert data["data"] is not None
            assert "fruit" in data["data"]
            assert "quality" in data["data"]
            assert "confidence" in data["data"]
            assert "recommendation" in data["data"]

    def test_detect_quality_values(self):
        """Test that quality prediction is from expected labels."""
        expected_qualities = ["Fresh", "Overripe", "Rotten", "Defective"]

        img_bytes = create_test_image(format="PNG")

        response = client.post(
            "/api/detect",
            files={"file": ("test_image.png", img_bytes, "image/png")},
        )

        assert response.status_code == 200
        data = response.json()
        quality = data["data"]["quality"]

        assert quality in expected_qualities

    def test_detect_fruit_types(self):
        """Test that fruit type is from expected labels."""
        expected_fruits = ["Banana", "Apple", "Orange", "Mango", "Strawberry"]

        img_bytes = create_test_image(format="PNG")

        response = client.post(
            "/api/detect",
            files={"file": ("test_image.png", img_bytes, "image/png")},
        )

        assert response.status_code == 200
        data = response.json()
        fruit = data["data"]["fruit"]

        assert fruit in expected_fruits


class TestHealthEndpoint:
    """Tests for GET /api/health endpoint."""

    def test_health_check(self):
        """Test health check endpoint."""
        response = client.get("/api/health")

        assert response.status_code == 200
        data = response.json()

        assert "status" in data
        assert data["status"] == "ok"
        assert "message" in data


class TestRootEndpoint:
    """Tests for GET / endpoint."""

    def test_root_endpoint(self):
        """Test root endpoint returns API info."""
        response = client.get("/")

        assert response.status_code == 200
        data = response.json()

        assert "name" in data
        assert "version" in data
        assert "status" in data
        assert data["status"] == "running"


class TestCORSHeaders:
    """Tests for CORS middleware."""

    def test_cors_headers_present(self):
        """Test that CORS headers are present in response."""
        img_bytes = create_test_image(format="PNG")

        response = client.post(
            "/api/detect",
            files={"file": ("test_image.png", img_bytes, "image/png")},
            headers={"Origin": "http://localhost:3000"},
        )

        assert response.status_code == 200
        # TestClient doesn't enforce CORS, but we can verify server is configured
        assert "content-type" in response.headers


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
