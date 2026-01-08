# Robust Roboflow Implementation - Quick Reference

## Start Backend (Development)

```bash
cd backend

# Windows
set ROBOFLOW_API_KEY=your_key_here
set MAX_RETRIES=3
set FALLBACK_ON_FAILURE=true
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Linux/Mac
export ROBOFLOW_API_KEY=your_key_here
export MAX_RETRIES=3
export FALLBACK_ON_FAILURE=true
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## Run Tests

```bash
cd backend

# All tests
pytest tests/test_model_service.py -v

# Specific retry test
pytest tests/test_model_service.py::TestModelServiceRetryLogic -v

# Quick run
pytest -q
```

## Test API via Swagger

1. Navigate to `http://127.0.0.1:8000/docs`
2. Find `POST /api/detect`
3. Click "Try it out"
4. Upload test image
5. Check logs for:
   - Inference duration
   - Retry attempts
   - Status code

## Test Flutter App

1. Open camera or pick image
2. Press "Analisis"
3. **Success**: Result screen appears
4. **Timeout**: Error dialog shows "Analisis melebihi batas waktu"
   - Tap "Coba Lagi" to retry
5. **Server Error**: Error dialog shows "Server inference sedang bermasalah"
   - Tap "Coba Lagi" to retry
6. **Network Error**: Shows connection tips

## Environment Variables

| Variable                | Default | Description                    |
| ----------------------- | ------- | ------------------------------ |
| `MAX_RETRIES`           | 3       | Max retry attempts             |
| `RETRY_BASE_DELAY`      | 1.0     | Initial retry delay (seconds)  |
| `FALLBACK_ON_FAILURE`   | false   | Return dummy result on failure |
| `HTTP_READ_TIMEOUT`     | 60.0    | Read timeout (seconds)         |
| `ROBOFLOW_API_KEY`      | -       | **REQUIRED** Roboflow API key  |
| `ROBOFLOW_WORKFLOW_URL` | -       | **REQUIRED** Workflow URL      |

## Error Messages (Frontend)

### Timeout (504)

```
Analisis melebihi batas waktu (timeout).

Silakan coba lagi atau gunakan:
• Jaringan yang lebih cepat
• Gambar dengan resolusi lebih rendah
• Pencahayaan yang lebih baik
```

→ Retry button shown ✅

### Server Error (502)

```
Server inference sedang bermasalah.

Silakan coba lagi nanti.
```

→ Retry button shown ✅

### Network Error

```
Tidak dapat terhubung ke server.

Pastikan:
• Server backend sedang berjalan (http://10.0.2.2:8000)
• Koneksi internet stabil
• IP/hostname benar
```

→ Retry button shown ✅

### File Validation (422, 400)

```
File tidak valid.

Gunakan file gambar (JPG, PNG) dengan ukuran ≤5MB.
```

→ NO retry button (not retryable)

## Retry Flow

```
User taps "Analisis"
          ↓
Backend attempt 1 → Timeout ⚠️
          ↓
Wait 1 second
          ↓
Backend attempt 2 → Timeout ⚠️
          ↓
Wait 2 seconds
          ↓
Backend attempt 3 → Success ✅
          ↓
Show result screen
```

## Logging Examples

**Success**:

```log
INFO - Calling Roboflow Workflow: POST https://detect.roboflow.com/workflows/...
INFO - Roboflow inference completed | duration=1.23s | status_code=200
```

**With Retry**:

```log
INFO - Calling Roboflow Workflow: ...
WARNING - Attempt 1 failed: ReadTimeout. Retrying in 1.0s...
INFO - Calling Roboflow Workflow: ...
INFO - Roboflow inference completed | duration=2.45s | status_code=200
```

**With Fallback**:

```log
WARNING - All inference attempts failed. Using fallback
WARNING - FALLBACK inference: fruit=Banana, quality=Fresh
```

## Configuration Files

### `.env.example` (Latest)

```env
# Retry Configuration
MAX_RETRIES=3
RETRY_BASE_DELAY=1.0
FALLBACK_ON_FAILURE=false

# HTTP Timeouts
HTTP_READ_TIMEOUT=60.0

# Required
ROBOFLOW_API_KEY=your_key
ROBOFLOW_WORKFLOW_URL=https://detect.roboflow.com/workflows/...
```

## Code Quick Reference

### Backend - Retry Call

```python
result = await retry_with_backoff(
    self._roboflow_workflow_inference,
    max_retries=self.max_retries,
    base_delay=self.retry_base_delay,
    image_bytes=image_bytes,
    filename=file.filename,
)
```

### Backend - Error Mapping

```python
if response.status_code == 504:
    raise TimeoutException(...)
if response.status_code == 502:
    raise ServerException(...)
```

### Frontend - Timeout

```dart
final streamedResponse = await request.send().timeout(
  const Duration(seconds: 75),
  onTimeout: () => throw TimeoutException(...),
);
```

### Frontend - Retry Check

```dart
if (ApiDetectionService.isRetryable(exception)) {
  // Show retry button
}
```

### Frontend - Error Dialog

```dart
showDialog(
  // Show error message + retry button
  // Auto-hide on non-retryable errors
);
```

## Troubleshooting

### "Network error: Cannot connect"

- Check backend is running: `python -m uvicorn app.main:app ...`
- Check IP is correct: `10.0.2.2:8000` (emulator) or `localhost` (device)
- Check firewall allows port 8000

### "Timeout: Inference timeout"

- Increase HTTP_READ_TIMEOUT (default: 60s)
- Use lower resolution images
- Check Roboflow service status
- Try with simpler workflow (fewer nodes)

### "Server error (502)"

- Check Roboflow API key is valid
- Check workflow URL is correct
- Check workflow is published
- Check Roboflow service status

### Tests fail with "respx not found"

- Run: `pip install -r requirements.txt`
- Run: `pip install respx==0.21.1`

## Files to Know

| File                                                | Purpose                              |
| --------------------------------------------------- | ------------------------------------ |
| `app/utils/retry.py`                                | Retry logic with exponential backoff |
| `app/services/model_service.py`                     | Main inference service               |
| `app/config.py`                                     | Environment configuration            |
| `lib/services/api_detection_service.dart`           | Flutter HTTP client                  |
| `lib/features/detection/screens/camera_screen.dart` | UI with retry                        |
| `tests/test_model_service.py`                       | Backend tests                        |
| `.env.example`                                      | Configuration template               |
| `README.md`                                         | Documentation                        |

## Key Features

✅ 3 retry attempts with exponential backoff  
✅ Configurable timeout (60s read for inference)  
✅ Error classification (timeout vs server vs network)  
✅ Fallback to dummy result (optional)  
✅ No API key in logs  
✅ Clear error messages  
✅ Retry button in UI  
✅ Full test coverage  
✅ Production-ready

## Production Deployment

```bash
# Set environment
export ROBOFLOW_API_KEY=production_key
export FALLBACK_ON_FAILURE=true
export HTTP_READ_TIMEOUT=70

# Start server
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4
```

---

**Last Updated**: January 8, 2026  
**Status**: ✅ Complete & Production-Ready
