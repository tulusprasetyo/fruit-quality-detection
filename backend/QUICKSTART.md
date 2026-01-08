# Quick Start Guide - Fruit Quality Detection API Backend

## 🚀 5-Minute Quick Start

### Prasyarat

- Python 3.10+
- pip (Python package manager)
- Internet connection (untuk download dependencies)

### Step-by-Step Setup (Windows)

#### 1. Install Dependencies (1 menit)

```powershell
cd backend
python -m pip install -r requirements.txt
```

#### 2. Run Server (1 menit)

```powershell
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Output yang diharapkan:

```
INFO:     Started server process [1234]
INFO:     Uvicorn running on http://0.0.0.0:8000 (Press CTRL+C to quit)
INFO:     Application startup complete
```

#### 3. Test API (1 menit)

**Buka di browser:**

- Swagger UI: http://127.0.0.1:8000/docs
- ReDoc: http://127.0.0.1:8000/redoc
- Health check: http://127.0.0.1:8000/api/health

**Test dengan curl (dari terminal lain):**

```powershell
# Create simple test image first (optional, atau gunakan image existing)
curl -X GET "http://127.0.0.1:8000/api/health"

# Response:
# {"status":"ok","message":"Fruit Quality Detection API is running"}
```

#### 4. Upload Image & Get Prediction

```powershell
curl -X POST "http://127.0.0.1:8000/api/detect" `
  -F "file=@C:\path\to\image.jpg"
```

Sample response:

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

---

### Step-by-Step Setup (Linux/Mac)

```bash
cd backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Run server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Test dengan curl:

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./image.jpg"
```

---

## 📱 Testing dari Flutter (Android Emulator)

Gunakan IP `10.0.2.2` di Flutter code:

```dart
final response = await http.post(
  Uri.parse('http://10.0.2.2:8000/api/detect'),
  body: formData,
);
```

Backend harus running dengan:

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

---

## 🧪 Run Tests

```bash
# All tests
pytest

# Verbose
pytest -v

# Quick summary
pytest -q

# Specific test
pytest tests/test_detect.py::TestDetectEndpoint::test_detect_valid_png_image -v
```

Semua 12 tests harus PASSED ✅

---

## 🌐 Swagger Documentation

Akses di: **http://127.0.0.1:8000/docs**

Di sini Anda bisa:

- ✅ Lihat semua endpoint
- ✅ Lihat request/response schema
- ✅ Test endpoint langsung (Try it out button)
- ✅ Copy curl command

---

## ❌ Troubleshooting

### Error: "No module named 'app'"

**Solusi:** Pastikan Anda run uvicorn dari folder `backend/`:

```bash
cd backend
uvicorn app.main:app --reload
```

### Error: "Address already in use"

**Solusi:** Port 8000 sudah digunakan. Gunakan port lain:

```bash
uvicorn app.main:app --port 8001
```

### Error: "CORS policy error"

**Solusi:** Pastikan Flutter origin ada di ALLOWED_ORIGINS di `.env`:

```env
ALLOWED_ORIGINS=http://10.0.2.2:8000,http://localhost:8000,*
```

### Error: "No file provided" pada test

**Solusi:** Pastikan file path benar atau gunakan Swagger UI di `/docs` untuk test.

---

## 📦 What's Included

- ✅ FastAPI application dengan CORS enabled
- ✅ POST /api/detect endpoint dengan validasi file
- ✅ GET /api/health health check endpoint
- ✅ Swagger documentation otomatis
- ✅ 12 comprehensive tests (semua passing)
- ✅ Async/await support
- ✅ Error handling & validation
- ✅ Docker support
- ✅ Environment configuration (.env)
- ✅ Requirements.txt dengan semua dependencies

---

## 🔄 Development Workflow

1. **Edit code** di folder `app/`
2. **Server auto-reload** (karena `--reload` flag)
3. **Run tests**: `pytest` atau `pytest -v`
4. **Check Swagger**: http://127.0.0.1:8000/docs
5. **Commit & push** ketika siap

---

## 📖 Dokumentasi Lengkap

Lihat:

- [README.md](README.md) - Dokumentasi lengkap API
- [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md) - Cara integrate dengan Flutter
- [.env.example](.env.example) - Environment variables template

---

**Status:** ✅ Ready for Development & Testing
