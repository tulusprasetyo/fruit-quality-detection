# 🍌 Fruit Quality Detection API

FastAPI backend untuk aplikasi deteksi kualitas buah menggunakan analisis gambar. Menerima upload gambar, menjalankan inference (dummy untuk tahap development), dan mengembalikan JSON terstruktur dengan jenis buah, kualitas, dan rekomendasi.

## 📋 Fitur Utama

- ✅ **POST /api/detect** - Upload gambar dan dapatkan prediksi kualitas buah
- ✅ **CORS Enabled** - Kompatibel dengan Flutter emulator (10.0.2.2) dan device real
- ✅ **Swagger UI** - Dokumentasi interaktif otomatis di `/docs`
- ✅ **File Validation** - Validasi tipe (JPEG, PNG, WebP) dan ukuran (≤5MB)
- ✅ **Async/Await** - Fully asynchronous untuk performa optimal
- ✅ **Error Handling** - Exception handlers dengan pesan error yang jelas
- ✅ **Comprehensive Tests** - Unit & integration tests dengan pytest
- ✅ **Docker Ready** - Dockerfile untuk deployment

## 🚀 Quick Start

### 1. Setup Environment (Windows)

```bash
# Navigate to project directory
cd backend

# Create virtual environment
python -m venv venv

# Activate virtual environment
venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
```

### 2. Setup Environment (Linux/Mac)

```bash
cd backend

python3 -m venv venv

source venv/bin/activate

pip install -r requirements.txt
```

### 3. Configure Environment Variables

```bash
# Copy .env.example to .env
cp .env.example .env

# Edit .env if needed (defaults work for local development)
# - MODEL_TYPE=dummy (for testing)
# - PORT=8000
# - ALLOWED_ORIGINS includes 10.0.2.2 for Android emulator
```

### 4. Run Development Server

```bash
# Using uvicorn directly (recommended for development)
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Or run with Python module syntax
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Server akan berjalan di: **http://127.0.0.1:8000**

Akses Swagger UI: **http://127.0.0.1:8000/docs**

---

## 🤖 Roboflow Workflow Integration (Production)

Backend menggunakan **Roboflow Workflow API** (serverless) untuk deteksi dan klasifikasi buah secara real-time.

### Workflow Setup

1. **Roboflow Workspace**: [https://app.roboflow.com/tulus-prasetyo-9nvot/workflows](https://app.roboflow.com/tulus-prasetyo-9nvot/workflows)
2. **Workflow Name**: `Detect and Classify`
3. **Status**: ✅ Save & Publish (Production)

### Environment Variables

**REQUIRED untuk production:**

```bash
# .env file
ROBOFLOW_API_KEY=3a9NbVTSQxtUE07gyFNt
ROBOFLOW_WORKSPACE=tulus-prasetyo-9nvot
ROBOFLOW_WORKFLOW_NAME=Detect and Classify
USE_ROBOFLOW_WORKFLOW=true
MODEL_TYPE=roboflow
```

### Workflow API Details

**Endpoint**: `POST https://detect.roboflow.com/workflows/{WORKSPACE}/{WORKFLOW_NAME}`

**Query Parameter**: `api_key={ROBOFLOW_API_KEY}`

**Request Body**: `multipart/form-data` dengan field `file` (image binary)

**Response Format**:

```json
{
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
```

### Quality Mapping

Backend memetakan Roboflow class labels ke kualitas buah:

| Class Label                            | Quality      | Recommendation                                |
| -------------------------------------- | ------------ | --------------------------------------------- |
| `fresh`, `good`, `segar`               | **Fresh**    | Siap dijual dengan kualitas terbaik           |
| `overripe`, `matang`, `terlalu matang` | **Overripe** | Gunakan segera atau olah menjadi produk lain  |
| `rotten`, `bad`, `busuk`               | **Rotten**   | Pisahkan dan jangan jual - buang atau kompos  |
| (other)                                | **Unknown**  | Perlu pemeriksaan manual oleh quality control |

### Response Format

Endpoint `/api/detect` mengembalikan format yang konsisten (tidak berubah):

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

---

## 🔄 Retry & Error Handling (Production Robustness)

Backend implement robust retry logic untuk menangani kegagalan transient dari Roboflow API:

### Retry Configuration

Via `.env`:

```env
# Retry Configuration
MAX_RETRIES=3                   # Number of retry attempts (default: 3)
RETRY_BASE_DELAY=1.0            # Initial delay in seconds (exponential backoff)
FALLBACK_ON_FAILURE=false       # Use dummy result if all retries fail (default: false)

# HTTP Timeouts (seconds)
HTTP_CONNECT_TIMEOUT=10.0       # Connection timeout
HTTP_READ_TIMEOUT=60.0          # Read timeout (inference dapat memakan 30-60 detik)
HTTP_WRITE_TIMEOUT=10.0         # Write timeout
HTTP_POOL_TIMEOUT=10.0          # Pool timeout
```

### Retry Behavior

1. **First Attempt**: POST to Roboflow Workflow API
2. **On Failure**: Wait for `base_delay` seconds, then retry
3. **Exponential Backoff**: Delay = `base_delay * (2 ^ (attempt - 1))`
   - Attempt 1: 1 second
   - Attempt 2: 2 seconds
   - Attempt 3: 4 seconds
4. **All Retries Fail**:
   - If `FALLBACK_ON_FAILURE=true`: Return dummy result (marked as `[FALLBACK]`)
   - If `FALLBACK_ON_FAILURE=false`: Return HTTP 502 or 504 error

### Error Mapping

| Error Type       | HTTP Status | Message                                                         | Cause                       |
| ---------------- | ----------- | --------------------------------------------------------------- | --------------------------- |
| Read Timeout     | **504**     | "Inference timeout. Roboflow membutuhkan waktu terlalu lama..." | Inference took > 60s        |
| Connect Timeout  | **504**     | "Koneksi ke Roboflow timeout..."                                | Cannot connect to Roboflow  |
| Network Error    | **502**     | "Network error. Periksa koneksi internet..."                    | DNS failure, no route, etc. |
| 5xx Server Error | **502**     | "Roboflow service error (5xx)"                                  | Roboflow API error          |
| Other Error      | **502**     | "Inference failed"                                              | Unexpected error            |

### Logging

Backend mencatat semua retry attempts tanpa expose API key:

```log
2025-01-08 10:30:45,123 - app.services.model_service - INFO - Processing image: banana.jpg, size: 45000 bytes
2025-01-08 10:30:45,124 - app.services.model_service - INFO - Calling Roboflow Workflow: POST https://detect.roboflow.com/workflows/... | timeout=60.0s
2025-01-08 10:30:46,500 - app.utils.retry - WARNING - Attempt 1 failed: ReadTimeout. Retrying in 1.0s... (2 retries left)
2025-01-08 10:30:47,501 - app.services.model_service - INFO - Calling Roboflow Workflow: POST https://detect.roboflow.com/workflows/... | timeout=60.0s
2025-01-08 10:30:48,750 - app.services.model_service - INFO - Roboflow inference completed | duration=1.20s | status_code=200
2025-01-08 10:30:48,751 - app.services.model_service - INFO - Roboflow response received (preview): {"predictions": [...]}
```

**Key Log Info**:

- Attempt number and retry delays
- Roboflow API call duration and status code
- Used fallback (if applicable)
- NO API keys or sensitive credentials logged

### Fallback Result

When `FALLBACK_ON_FAILURE=true` and all retries exhausted:

```json
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh",
    "confidence": 87.5,
    "recommendation": "[FALLBACK] Siap dijual dengan kualitas terbaik - Harap verifikasi manual"
  },
  "message": null
}
```

**Note**: Fallback result direkomendasikan untuk development/staging. Untuk production dengan high stakes, set `FALLBACK_ON_FAILURE=false` dan return proper error ke user.

### Production Recommendations

For better reliability:

1. **Set Long Read Timeout**: `HTTP_READ_TIMEOUT=60` atau lebih tinggi
2. **Enable Fallback**: `FALLBACK_ON_FAILURE=true` untuk UX yang lebih smooth
3. **Monitor Logs**: Jika fallback sering digunakan, investigasi:
   - Roboflow service availability
   - Network latency
   - Workflow complexity (gunakan simpler models)
4. **If Roboflow consistently slow** (>30s):
   - Reduce workflow complexity (remove classification if not needed)
   - Lower image resolution atau implement preprocessing
   - Contact Roboflow untuk upgrade ke tier dengan prioritas

### Testing Retry Logic

Comprehensive tests tersedia di `tests/test_model_service.py`:

```bash
# Run model service tests (includes retry scenarios)
pytest tests/test_model_service.py -v

# Run specific retry test
pytest tests/test_model_service.py::TestModelServiceRetryLogic::test_roboflow_timeout_then_success -v
```

**Scenarios tested**:

- ✅ Success on first attempt
- ✅ Timeout then success (retry works)
- ✅ Server 5xx error then success
- ✅ All retries fail (no fallback) → 504 error
- ✅ All retries fail (with fallback) → dummy result
- ✅ Connection timeout
- ✅ Network error
- ✅ Quality parsing (Fresh/Overripe/Rotten)

### Testing Response Format

Endpoint `/api/detect` mengembalikan format yang konsisten (tidak berubah):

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

### Testing dengan Real Workflow

1. **Start Backend**:

   ```bash
   uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
   ```

2. **Upload Gambar via Swagger**:

   - Buka [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)
   - Expand `POST /api/detect`
   - Click "Try it out"
   - Upload gambar pisang
   - Execute

3. **Verify Response**:

   - Status: `success`
   - `fruit`: `"Banana"`
   - `quality`: `Fresh | Rotten | Overripe | Unknown`
   - `confidence`: > 80% (untuk buah rusak harus confident)

4. **Error Handling**:
   - HTTP 502: Roboflow Workflow API error
   - HTTP 500: Backend internal error
   - HTTP 400: Invalid file format/size

### Logging

Backend mencetak detailed logs untuk debugging:

```
2025-01-08 10:30:45 - app.services.model_service - INFO - Calling Roboflow Workflow: https://detect.roboflow.com/workflows/tulus-prasetyo-9nvot/Detect and Classify
2025-01-08 10:30:46 - app.services.model_service - INFO - Roboflow response received: {"predictions": [...]}
2025-01-08 10:30:46 - app.services.model_service - INFO - Best prediction: label='fresh_banana' | confidence=95.2%
```

---

## 📡 API Endpoints

### POST /api/detect

Mendeteksi kualitas buah dari gambar yang di-upload.

**Request:**

- **Method**: POST
- **Content-Type**: multipart/form-data
- **Parameter**:
  - `file` (required): Image file (JPEG, PNG, atau WebP)
  - Max size: 5 MB

**Response (HTTP 200 - Success):**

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

**Response (HTTP 400 - Error):**

```json
{
  "detail": "File type 'text/plain' not allowed. Allowed types: image/jpeg, image/png, image/webp"
}
```

**Error Status Codes:**

- **400**: Invalid file type, file too large, atau file tidak valid
- **413**: File size exceeds limit
- **500**: Internal server error

### GET /api/health

Health check endpoint.

**Response (HTTP 200):**

```json
{
  "status": "ok",
  "message": "Fruit Quality Detection API is running"
}
```

### GET /

Root endpoint dengan informasi API.

**Response (HTTP 200):**

```json
{
  "name": "Fruit Quality Detection API",
  "version": "1.0.0",
  "status": "running",
  "docs": "/docs",
  "redoc": "/redoc"
}
```

## 📤 Testing dengan curl

### Test 1: Upload gambar PNG

```bash
# Pastikan ada file test image, atau gunakan placeholder
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -H "accept: application/json" \
  -F "file=@./tests/assets/sample_fruit.png"
```

### Test 2: Upload gambar JPEG

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -H "accept: application/json" \
  -F "file=@./sample_banana.jpg"
```

### Test 3: Upload file yang terlalu besar (harus reject)

```bash
# Buat file besar terlebih dahulu (> 5MB)
# Maka akan error 400
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./large_file.png"
```

### Test 4: Upload file dengan tipe yang salah (harus reject)

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./document.pdf"
```

### Test 5: Health check

```bash
curl -X GET "http://127.0.0.1:8000/api/health"
```

## 🧪 Menjalankan Tests

### Run semua tests

```bash
pytest
```

### Run tests dengan verbose output

```bash
pytest -v
```

### Run tests dengan output yang ringkas

```bash
pytest -q
```

### Run test file spesifik

```bash
pytest tests/test_detect.py -v
```

### Run test dengan coverage report

```bash
pytest --cov=app tests/
```

### Test yang tersedia:

1. ✅ **test_detect_valid_png_image** - Test dengan gambar PNG valid
2. ✅ **test_detect_valid_jpeg_image** - Test dengan gambar JPEG valid
3. ✅ **test_detect_valid_webp_image** - Test dengan gambar WebP valid
4. ✅ **test_detect_invalid_file_type** - Test dengan tipe file invalid (reject)
5. ✅ **test_detect_file_too_large** - Test dengan file > 5MB (reject)
6. ✅ **test_detect_no_file_provided** - Test tanpa file (reject)
7. ✅ **test_detect_response_structure** - Verify struktur JSON response
8. ✅ **test_detect_quality_values** - Verify quality dalam daftar yang valid
9. ✅ **test_detect_fruit_types** - Verify fruit type dalam daftar yang valid
10. ✅ **test_health_check** - Test health endpoint
11. ✅ **test_root_endpoint** - Test root endpoint
12. ✅ **test_cors_headers_present** - Test CORS headers

## 🔧 Struktur Project

```
backend/
├─ app/
│  ├─ __init__.py
│  ├─ main.py                    # FastAPI app initialization, CORS setup
│  ├─ config.py                  # Configuration from .env
│  ├─ api/
│  │  ├─ __init__.py
│  │  └─ detect.py              # POST /api/detect endpoint
│  ├─ services/
│  │  ├─ __init__.py
│  │  └─ model_service.py       # Inference logic (dummy for now)
│  ├─ schemas/
│  │  ├─ __init__.py
│  │  └─ prediction.py          # Pydantic models (request/response)
│  └─ utils/
│     ├─ __init__.py
│     └─ image_utils.py         # Image validation & processing
├─ tests/
│  ├─ __init__.py
│  ├─ conftest.py               # pytest configuration
│  ├─ test_detect.py            # Unit & integration tests
│  └─ assets/                    # Test data (sample images)
├─ .env.example                  # Environment variables template
├─ .env                          # (Create from .env.example)
├─ requirements.txt              # Python dependencies
├─ Dockerfile                    # Docker image definition
├─ README.md                     # This file
└─ pytest.ini (optional)         # pytest configuration

```

## 🐳 Docker Deployment

### Build Docker Image

```bash
docker build -t fruit-quality-api .
```

### Run Container

```bash
docker run -p 8000:8000 fruit-quality-api
```

### Run dengan environment variables

```bash
docker run -p 8000:8000 \
  -e MODEL_TYPE=dummy \
  -e ROBOFLOW_API_KEY=your_api_key \
  fruit-quality-api
```

### Health check

Container memiliki built-in health check yang memeriksa endpoint `/api/health` setiap 30 detik.

## 🔐 Security & Configuration

### Validasi File

- **Tipe file**: Hanya `image/jpeg`, `image/png`, `image/webp`
- **Ukuran maksimal**: 5 MB (configurable via `MAX_UPLOAD_MB` di `.env`)
- **File verification**: PIL Image.verify() untuk memastikan file valid

### CORS Configuration

Configured untuk development:

- `http://localhost:3000`
- `http://localhost:8080`
- `http://10.0.2.2:8000` (Android emulator)
- `http://10.0.2.2:3000` (Flutter dev server on emulator)
- `http://127.0.0.1:8000` (Local machine)
- `*` (All origins - hanya untuk development)

**Untuk production**, edit `ALLOWED_ORIGINS` di `app/config.py` atau `.env`.

### Environment Variables

File `.env` dapat di-customize:

```env
# Server
HOST=0.0.0.0
PORT=8000
RELOAD=true

# Model (dummy untuk sekarang)
MODEL_TYPE=dummy
ROBOFLOW_API_KEY=your_key_here

# Upload
MAX_UPLOAD_MB=5

# Logging
LOG_LEVEL=info
```

## 🔄 Integration Points (TODO untuk tahap selanjutnya)

### Roboflow Integration

Placeholder sudah disiapkan di `app/services/model_service.py`:

- Method `_roboflow_inference()` (commented)
- Gunakan `ROBOFLOW_API_KEY` dan `ROBOFLOW_MODEL_ID` dari env

Contoh implementasi (untuk di-uncomment nanti):

```python
# Uncomment _roboflow_inference method
# Set MODEL_TYPE=roboflow di .env
# Implement httpx request ke Roboflow API
```

### Local YOLO Model

Placeholder untuk local YOLO model inference:

- Method `_local_yolo_inference()` (commented)
- Integrate dengan `ultralytics` package

## 🎯 Testing dari Flutter Android Emulator

### 1. Pastikan Backend Berjalan

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

### 2. Dari Flutter App, gunakan IP 10.0.2.2

```dart
final response = await http.post(
  Uri.parse('http://10.0.2.2:8000/api/detect'),
  body: formData,
);
```

### 3. Atau gunakan localhost jika menggunakan device real

```dart
final response = await http.post(
  Uri.parse('http://localhost:8000/api/detect'),
  body: formData,
);
```

## 📊 Response Format

Semua responses mengikuti format yang konsisten:

**Success (200):**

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

**Error (4xx/5xx):**

```json
{
  "detail": "Error message describing what went wrong"
}
```

## 🐛 Debugging

### Enable Debug Logging

Edit `.env`:

```env
LOG_LEVEL=debug
```

### Check Server Logs

Uvicorn akan output detailed logs termasuk:

- Request method, path, dan status code
- Processing time
- Errors dan exceptions

### Test Endpoint dengan Swagger UI

1. Buka http://127.0.0.1:8000/docs
2. Klik "Try it out" pada endpoint yang ingin ditest
3. Upload file dan lihat response

## 📦 Dependencies

Lihat `requirements.txt` untuk semua dependencies:

- **fastapi** - Web framework
- **uvicorn** - ASGI server
- **python-multipart** - Support multipart/form-data
- **pillow** - Image processing
- **opencv-python** - Computer vision (optional, untuk integrasi model)
- **requests** - HTTP client (untuk API calls ke Roboflow)
- **python-dotenv** - Environment variables
- **pytest** - Testing framework
- **pytest-asyncio** - Async test support
- **httpx** - Async HTTP client for testing

## 🤝 Contributing

Untuk menambah fitur:

1. Create branch baru
2. Implement feature dengan tests
3. Ensure pytest lulus: `pytest`
4. Ensure code clean: Manual review atau gunakan linter

## 📝 License

MIT License

## 🆘 Troubleshooting

### Error: "ModuleNotFoundError: No module named 'app'"

**Solusi**: Pastikan Anda menjalankan uvicorn dari folder `backend/`:

```bash
cd backend
uvicorn app.main:app --reload
```

### Error: "Address already in use"

**Solusi**: Port 8000 sudah digunakan. Gunakan port lain:

```bash
uvicorn app.main:app --port 8001
```

### Error: "CORS error" dari Flutter

**Solusi**: Pastikan `ALLOWED_ORIGINS` di `.env` atau `app/config.py` mencakup origin Flutter Anda (10.0.2.2 untuk emulator).

### Error: "File too large"

**Solusi**: File upload > 5MB. Kurangi ukuran atau ubah `MAX_UPLOAD_MB` di `.env`.

### Tests Gagal

**Solusi**:

1. Pastikan `pytest` dan dependencies terinstall: `pip install -r requirements.txt`
2. Jalankan dari folder `backend/`: `pytest`
3. Lihat error message untuk detail

## 📞 Support

Untuk issues atau pertanyaan, buat issue atau hubungi maintainer.

---

**Versi**: 1.0.0  
**Last Updated**: January 2025  
**Status**: Ready for Development/Testing
