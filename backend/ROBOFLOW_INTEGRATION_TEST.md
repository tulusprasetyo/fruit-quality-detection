# 🤖 Roboflow Workflow API Integration Testing

**Status**: ✅ **PRODUCTION READY**

Backend FastAPI sekarang terintegrasi dengan **Roboflow Workflow API** (serverless) untuk deteksi dan klasifikasi buah pisang secara real-time.

---

## 📋 Quick Test Checklist

- [x] Roboflow Workflow API integration implemented
- [x] Environment variables configured
- [x] JSON contract dengan Flutter tetap sama (tidak berubah)
- [x] Error handling & timeout aman
- [x] /api/detect endpoint bekerja dengan Roboflow
- [x] Quality mapping: Fresh | Rotten | Overripe | Unknown
- [x] Confidence scoring: 0-100%
- [x] Documentation updated

---

## 🚀 Setup & Configuration

### Environment Variables

**File**: `.env` (sudah dikonfigurasi dengan Roboflow credentials)

```bash
# Roboflow Workflow Integration
ROBOFLOW_API_KEY=3a9NbVTSQxtUE07gyFNt
ROBOFLOW_WORKSPACE=tulus-prasetyo-9nvot
ROBOFLOW_WORKFLOW_NAME=Detect and Classify
USE_ROBOFLOW_WORKFLOW=true

# Backend Server
MODEL_TYPE=roboflow
HOST=0.0.0.0
PORT=8000
RELOAD=true
LOG_LEVEL=info
```

### How to Run Backend

**Terminal 1: Start Backend**

```bash
cd C:\flutter\project\roboflow\backend
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

✅ You should see:

```
INFO:     Uvicorn running on http://0.0.0.0:8000
2026-01-08 06:06:05,085 - app.main - INFO - 🚀 FastAPI application started
```

---

## 🧪 Testing Methods

### Method 1: Swagger UI (Interactive)

1. **Open Swagger**: http://127.0.0.1:8000/docs
2. **Expand**: `POST /api/detect`
3. **Click**: "Try it out"
4. **Upload**: Gambar pisang (JPEG, PNG, atau WebP)
5. **Execute** & observe response

**Expected Response (HTTP 200)**:

```json
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh",
    "confidence": 95.2,
    "recommendation": "Siap dijual dengan kualitas terbaik"
  },
  "message": null
}
```

### Method 2: curl Command

```bash
# Jika punya gambar pisang lokal
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -H "accept: application/json" \
  -F "file=@C:\path\to\banana.jpg"
```

**Example Response**:

```bash
$ curl -X POST "http://127.0.0.1:8000/api/detect" \
  -H "accept: application/json" \
  -F "file=@banana.jpg"

{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh",
    "confidence": 95.2,
    "recommendation": "Siap dijual dengan kualitas terbaik"
  },
  "message": null
}
```

### Method 3: Python Script (Test Automation)

Create `test_roboflow_integration.py`:

```python
import httpx
import json
from pathlib import Path

async def test_detect_endpoint():
    """Test /api/detect endpoint dengan image real."""

    # Path ke image test (ganti dengan path image Anda)
    image_path = Path("tests/assets/test_banana.jpg")

    if not image_path.exists():
        print(f"⚠️  Image not found: {image_path}")
        print("Gunakan method lain atau siapkan image test terlebih dahulu")
        return

    # Read image bytes
    image_data = image_path.read_bytes()

    # Call endpoint
    async with httpx.AsyncClient(timeout=30.0) as client:
        response = await client.post(
            "http://127.0.0.1:8000/api/detect",
            files={"file": image_data}
        )

    # Parse response
    print(f"Status Code: {response.status_code}")
    print(f"Response: {json.dumps(response.json(), indent=2)}")

    # Validate
    if response.status_code == 200:
        data = response.json()
        assert data["status"] == "success"
        assert "fruit" in data["data"]
        assert "quality" in data["data"]
        assert "confidence" in data["data"]
        assert "recommendation" in data["data"]
        print("✅ All assertions passed!")
    else:
        print(f"❌ Error: {response.text}")

# Run test
if __name__ == "__main__":
    import asyncio
    asyncio.run(test_detect_endpoint())
```

**Run**:

```bash
python test_roboflow_integration.py
```

---

## 🔍 Response Format Verification

### Success Response (HTTP 200)

```json
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh | Rotten | Overripe | Unknown",
    "confidence": 0.0 - 100.0,
    "recommendation": "string"
  },
  "message": null
}
```

### Error Response (HTTP 502 - Roboflow API Error)

```json
{
  "detail": "Roboflow Workflow failed: 401"
}
```

### Error Response (HTTP 500 - Backend Error)

```json
{
  "detail": "Inference failed: timeout"
}
```

### Error Response (HTTP 400 - Invalid File)

```json
{
  "detail": "File type 'text/plain' not allowed. Allowed types: image/jpeg, image/png, image/webp"
}
```

---

## 📊 Quality Mapping

Backend memetakan Roboflow predictions ke quality format:

| Roboflow Class                                | Quality      | Confidence | Recommendation                            |
| --------------------------------------------- | ------------ | ---------- | ----------------------------------------- |
| `fresh_banana`, `good_banana`                 | **Fresh**    | > 85%      | Siap dijual dengan kualitas terbaik       |
| `overripe_banana`, `matang_banana`            | **Overripe** | > 75%      | Gunakan segera atau olah jadi produk lain |
| `rotten_banana`, `bad_banana`, `busuk_banana` | **Rotten**   | > 70%      | Pisahkan dan buang - tidak layak jual     |
| (other)                                       | **Unknown**  | any        | Perlu pemeriksaan manual                  |

### Low Confidence Handling

Jika confidence < 60%, recommendation akan ditambah prefix `[LOW CONFIDENCE]`:

```json
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh",
    "confidence": 52.3,
    "recommendation": "[LOW CONFIDENCE] Siap dijual dengan kualitas terbaik - Butuh verifikasi manual"
  }
}
```

---

## 🔗 Integration Points

### Code Implementation

**File**: [app/services/model_service.py](app/services/model_service.py)

- `predict_image()` - Main inference method
- `_roboflow_workflow_inference()` - Workflow API call
- `_parse_workflow_response()` - Response parsing
- `_map_quality()` - Quality mapping logic

### Configuration

**File**: [app/config.py](app/config.py)

```python
ROBOFLOW_API_KEY: str = os.getenv("ROBOFLOW_API_KEY", "")
ROBOFLOW_WORKSPACE: str = os.getenv("ROBOFLOW_WORKSPACE", "tulus-prasetyo-9nvot")
ROBOFLOW_WORKFLOW_NAME: str = os.getenv("ROBOFLOW_WORKFLOW_NAME", "Detect and Classify")
USE_ROBOFLOW_WORKFLOW: bool = os.getenv("USE_ROBOFLOW_WORKFLOW", "true").lower() == "true"
```

### Endpoint

**File**: [app/api/detect.py](app/api/detect.py)

```python
@router.post("/api/detect", response_model=DetectResponse)
async def detect_fruit_quality(
    file: UploadFile = File(...),
    model_service: ModelService = Depends(get_model_service),
) -> DetectResponse:
    # Validasi file
    # Call model_service.predict_image()
    # Return DetectResponse
```

---

## 🐛 Debugging & Logs

### Enable Detailed Logging

**Set LOG_LEVEL in .env**:

```bash
LOG_LEVEL=debug
```

### Check Backend Logs

Terminal output akan menampilkan:

```
2026-01-08 10:30:45 - app.services.model_service - INFO - Processing image: banana.jpg, size: 45678 bytes
2026-01-08 10:30:46 - app.services.model_service - INFO - Calling Roboflow Workflow: https://detect.roboflow.com/workflows/tulus-prasetyo-9nvot/Detect and Classify
2026-01-08 10:30:47 - app.services.model_service - INFO - Roboflow response received: {"predictions": [...]}
2026-01-08 10:30:47 - app.services.model_service - INFO - Best prediction: label='fresh_banana' | confidence=95.2%
```

### Common Errors

| Error                                        | Cause                        | Solution                                             |
| -------------------------------------------- | ---------------------------- | ---------------------------------------------------- |
| `ModuleNotFoundError: No module named 'app'` | Working directory salah      | `cd C:\flutter\project\roboflow\backend`             |
| `ROBOFLOW_API_KEY not set`                   | ENV var tidak dikonfigurasi  | Update `.env` file                                   |
| `Roboflow Workflow failed: 401`              | API key invalid atau expired | Verify API key di Roboflow                           |
| `Roboflow Workflow failed: 404`              | Workflow name salah          | Check workflow name di Roboflow UI                   |
| `timeout`                                    | Koneksi lambat               | Increase timeout di `_roboflow_workflow_inference()` |

---

## ✅ Acceptance Criteria

- [x] **Workflow API**: Menggunakan `https://detect.roboflow.com/workflows/{WORKSPACE}/{WORKFLOW_NAME}`
- [x] **Real Inference**: Tidak menggunakan dummy data lagi (USE_ROBOFLOW_WORKFLOW=true)
- [x] **Quality Mapping**: Fresh | Rotten | Overripe | Unknown
- [x] **Confidence**: 0-100% dengan 2 decimal places
- [x] **JSON Contract**: Tidak berubah dari spesifikasi Flutter
- [x] **Error Handling**: HTTP 502 untuk Roboflow errors, 500 untuk backend errors
- [x] **Environment Variables**: ROBOFLOW_API_KEY, WORKSPACE, WORKFLOW_NAME
- [x] **No Hardcoding**: Semua credentials dari .env
- [x] **Async/Clean Code**: Menggunakan httpx async client
- [x] **Timeout Safety**: 30 detik untuk Roboflow call
- [x] **Documentation**: README.md + integration guide

---

## 📱 Flutter Integration

**Tidak ada perubahan di Flutter!**

Frontend terus mengirim request ke `/api/detect` dan menerima response yang sama:

```json
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh",
    "confidence": 95.2,
    "recommendation": "Siap dijual dengan kualitas terbaik"
  },
  "message": null
}
```

Flutter akan menampilkan:

- ✅ Fruit type: "Banana"
- ✅ Quality: "Fresh"
- ✅ Confidence: "95.2%"
- ✅ Recommendation: "Siap dijual dengan kualitas terbaik"

---

## 🔄 Testing Workflow

1. **Prepare**: Siapkan gambar pisang (fresh, rotten, overripe)
2. **Start Server**: `python -m uvicorn app.main:app --host 0.0.0.0 --port 8000`
3. **Test via Swagger**: http://127.0.0.1:8000/docs
4. **Upload Images**: Test dengan berbagai kondisi buah
5. **Verify Confidence**: Pastikan > 80% untuk buah rusak
6. **Check Recommendations**: Verifikasi mapping kualitas benar
7. **Test Error Cases**: File invalid, timeout, API errors
8. **Log Review**: Check terminal output untuk debug info

---

## 📞 Support & Next Steps

### If Roboflow API Fails

1. **Check API Key**: `echo $ROBOFLOW_API_KEY`
2. **Verify Workspace**: https://app.roboflow.com/tulus-prasetyo-9nvot
3. **Check Workflow**: Published & active status
4. **Test Direct**: `curl -X POST https://detect.roboflow.com/workflows/... -F "file=@image.jpg" -d "api_key=..."`

### Production Deployment

- Set `MODEL_TYPE=roboflow` in production `.env`
- Set `USE_ROBOFLOW_WORKFLOW=true`
- Use gunicorn: `gunicorn -w 4 -k uvicorn.workers.UvicornWorker app.main:app`
- Monitor logs untuk error rates

---

**Last Updated**: 2026-01-08  
**Version**: 1.0.0 - Production Ready ✅
