# Quick Reference - Commands & URLs

## 🚀 Server Commands

### Start Server

```bash
cd backend
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Start Server (Alternative)

```bash
cd backend
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Start Server Without Auto-Reload (Production)

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

### Change Port

```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8001
```

---

## 🧪 Test Commands

### Run All Tests

```bash
pytest
```

### Run with Verbose Output

```bash
pytest -v
```

### Run Specific Test Class

```bash
pytest tests/test_detect.py::TestDetectEndpoint -v
```

### Run Specific Test

```bash
pytest tests/test_detect.py::TestDetectEndpoint::test_detect_valid_png_image -v
```

### Run with Coverage

```bash
pytest --cov=app tests/
```

### Run Tests in Quiet Mode

```bash
pytest -q
```

---

## 🌐 API URLs

### Health Check

```
GET http://127.0.0.1:8000/api/health
```

### Root Endpoint

```
GET http://127.0.0.1:8000/
```

### Detect Endpoint

```
POST http://127.0.0.1:8000/api/detect
Content-Type: multipart/form-data
Field: file (image file)
```

### Swagger Documentation

```
http://127.0.0.1:8000/docs
```

### ReDoc Documentation

```
http://127.0.0.1:8000/redoc
```

### OpenAPI JSON

```
http://127.0.0.1:8000/openapi.json
```

---

## 📡 curl Commands

### Test Health Check

```bash
curl -X GET "http://127.0.0.1:8000/api/health"
```

### Test Root

```bash
curl -X GET "http://127.0.0.1:8000/"
```

### Upload Image (JPEG)

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./image.jpg"
```

### Upload Image (PNG)

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -H "accept: application/json" \
  -F "file=@./image.png"
```

### Upload Image (WebP)

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./image.webp"
```

### Upload with Verbose Output

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./image.jpg" \
  -v
```

### Save Response to File

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./image.jpg" \
  -o response.json
```

### Pretty Print JSON Response

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./image.jpg" | python -m json.tool
```

---

## 📁 Directory Navigation

### Go to Backend

```bash
cd c:\flutter\project\roboflow\backend
```

### Go to App

```bash
cd c:\flutter\project\roboflow\backend\app
```

### Go to Tests

```bash
cd c:\flutter\project\roboflow\backend\tests
```

---

## 🐳 Docker Commands

### Build Docker Image

```bash
cd backend
docker build -t fruit-quality-api .
```

### Run Docker Container

```bash
docker run -p 8000:8000 fruit-quality-api
```

### Run with Environment Variables

```bash
docker run -p 8000:8000 \
  -e MODEL_TYPE=dummy \
  -e ROBOFLOW_API_KEY=your_key \
  fruit-quality-api
```

### Run Interactive

```bash
docker run -it -p 8000:8000 fruit-quality-api
```

### List Docker Images

```bash
docker images | grep fruit-quality
```

### Remove Docker Image

```bash
docker rmi fruit-quality-api
```

---

## 🔧 Environment Setup

### Create Virtual Environment (Windows)

```bash
python -m venv venv
```

### Activate Virtual Environment (Windows)

```bash
venv\Scripts\activate
```

### Activate Virtual Environment (Linux/Mac)

```bash
source venv/bin/activate
```

### Install Requirements

```bash
pip install -r requirements.txt
```

### Update Requirements (if needed)

```bash
pip freeze > requirements.txt
```

### Deactivate Virtual Environment

```bash
deactivate
```

---

## 📝 File Editing

### View .env

```bash
cat .env
```

### Edit .env (Windows)

```bash
notepad .env
```

### Edit .env (Linux/Mac)

```bash
nano .env
# or
vim .env
```

### Create Test Image (Python)

```bash
python -c "from PIL import Image; Image.new('RGB', (100, 100), color='red').save('test.png'); print('Test image created: test.png')"
```

---

## 🔍 Debugging

### Check Python Version

```bash
python --version
```

### Check if FastAPI App Imports

```bash
python -c "from app.main import app; print('App imported successfully')"
```

### Check if pytest is Installed

```bash
pytest --version
```

### Run with Debug Logs

```bash
# Set environment variable
set LOG_LEVEL=debug
# or
export LOG_LEVEL=debug

# Then run uvicorn
uvicorn app.main:app --reload
```

### Check Open Ports (Windows)

```bash
netstat -ano | findstr :8000
```

### Check Open Ports (Linux/Mac)

```bash
lsof -i :8000
```

---

## 📊 Monitoring

### Check Server Status

```bash
curl http://127.0.0.1:8000/api/health
```

### Check API Response Time

```bash
curl -w "Time: %{time_total}s\n" http://127.0.0.1:8000/api/health
```

### Monitor Logs (Linux/Mac)

```bash
tail -f server.log
```

---

## 🔐 Security Check

### Scan for Common Vulnerabilities

```bash
pip install safety
safety check
```

### Check Code Quality

```bash
pip install pylint
pylint app/
```

---

## 📦 Dependency Management

### List Installed Packages

```bash
pip list
```

### Check for Outdated Packages

```bash
pip list --outdated
```

### Upgrade Package

```bash
pip install --upgrade fastapi
```

---

## 📱 Flutter Testing

### For Android Emulator

Base URL: `http://10.0.2.2:8000`

```dart
final response = await http.post(
  Uri.parse('http://10.0.2.2:8000/api/detect'),
  body: formData,
);
```

### For Physical Device

Replace `10.0.2.2` with your machine IP address:

```bash
# Find your IP
ipconfig  # Windows
ifconfig  # Linux/Mac
```

---

## 🚨 Common Issues Quick Fixes

### Error: "Address already in use"

```bash
# Kill process on port 8000
# Windows:
netstat -ano | findstr :8000
taskkill /PID <PID> /F

# Linux/Mac:
lsof -i :8000 | grep LISTEN
kill -9 <PID>

# Or use different port:
uvicorn app.main:app --port 8001
```

### Error: "No module named 'app'"

```bash
# Make sure you're in backend folder
cd backend
uvicorn app.main:app --reload
```

### CORS Error

```bash
# Check .env ALLOWED_ORIGINS
cat .env

# Make sure backend runs with --host 0.0.0.0
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

### Tests Fail

```bash
# Reinstall dependencies
pip install -r requirements.txt

# Run verbose
pytest -v

# Check specific test
pytest tests/test_detect.py::TestDetectEndpoint::test_detect_valid_png_image -v
```

---

## 📚 Documentation Files

Location: `c:\flutter\project\roboflow\backend\`

- `README.md` - Full documentation
- `QUICKSTART.md` - 5-minute guide
- `API_REFERENCE.md` - API endpoints
- `INTEGRATION_GUIDE.md` - Flutter integration
- `SETUP_SUMMARY.md` - Overview
- `DELIVERY_CHECKLIST.md` - Verification
- `FILE_MANIFEST.md` - Project structure
- `SETUP.md` - This file

---

## ⌨️ Keyboard Shortcuts

### Stop Server

```
Ctrl + C
```

### Exit Python

```
Ctrl + Z (Windows) or Ctrl + D (Linux/Mac)
```

### Clear Terminal

```
clear (Linux/Mac)
cls (Windows)
```

---

## 🔗 Useful Links

- **FastAPI Docs**: https://fastapi.tiangolo.com/
- **Uvicorn**: https://www.uvicorn.org/
- **Pytest**: https://docs.pytest.org/
- **Docker**: https://docs.docker.com/
- **Pydantic**: https://docs.pydantic.dev/

---

## 💡 Tips & Tricks

### Pretty Print JSON in Terminal

```bash
# Using Python
python -m json.tool < response.json

# Using jq (if installed)
curl ... | jq .
```

### Watch Test Results

```bash
# Windows (requires 'watch' package)
watch pytest

# Linux/Mac
watch pytest
```

### Run Server in Background (Linux/Mac)

```bash
nohup uvicorn app.main:app --host 0.0.0.0 --port 8000 &
```

### Use Alternative Port

```bash
# If 8000 is busy, try 8001
uvicorn app.main:app --port 8001
```

---

**Quick Reference v1.0** | January 2025
