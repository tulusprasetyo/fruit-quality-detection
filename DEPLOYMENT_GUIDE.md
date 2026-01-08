# 🚀 Panduan Deployment - Aplikasi Deteksi Kualitas Buah

> **Status**: Production Ready ✅  
> **Terakhir diupdate**: January 8, 2026

---

## 📋 Daftar Isi

1. [Quick Start (5 menit)](#quick-start)
2. [Local Development](#local-development)
3. [Testing](#testing)
4. [Mobile App Deployment](#mobile-app-deployment)
5. [Backend Deployment](#backend-deployment)
6. [Production Checklist](#production-checklist)
7. [Troubleshooting](#troubleshooting)

---

## 🏃 Quick Start

### A. Jalankan Backend API Lokal

```bash
# 1. Buka terminal dan navigate ke backend
cd backend

# 2. Buat virtual environment
python -m venv venv

# 3. Aktifkan virtual environment
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# 4. Install dependencies
pip install -r requirements.txt

# 5. Jalankan server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

✅ API siap di: http://localhost:8000  
📚 Swagger UI: http://localhost:8000/docs

### B. Jalankan Flutter App

```bash
# 1. Buka terminal baru di root project
# Pastikan Flutter terinstall: flutter --version

# 2. Dapatkan dependencies
flutter pub get

# 3. Jalankan di device/emulator
flutter run

# Atau untuk emulator Android tertentu:
flutter run -d emulator-5554
```

✅ App siap untuk testing di emulator/device

---

## 💻 Local Development

### Setup Lengkap untuk Developer

#### 1. **Prerequisites**

```
✅ Flutter SDK (3.0.0+)
✅ Python 3.10+
✅ Git
✅ Android Studio (untuk Android dev)
✅ Xcode (untuk iOS dev - macOS only)
✅ Visual Studio Code (recommended editor)
```

#### 2. **Verifikasi Instalasi**

```bash
flutter --version
python --version
dart --version
```

#### 3. **Clone/Setup Project**

```bash
# Jika baru di-clone
git clone <repo-url>
cd roboflow

# Install Flutter dependencies
flutter pub get

# Install backend dependencies
cd backend
python -m venv venv
venv\Scripts\activate  # Windows
source venv/bin/activate  # Linux/Mac
pip install -r requirements.txt
```

### Backend Development

```bash
# Development dengan auto-reload
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Dengan logging yang lebih verbose
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000 --log-level debug
```

**API Endpoints:**

```
POST   /api/detect        - Upload gambar untuk deteksi
GET    /api/health        - Check health endpoint
GET    /docs              - Interactive API documentation
GET    /redoc             - ReDoc documentation
```

### Flutter Development

```bash
# Mode debug (dengan hot reload)
flutter run -v

# Mode release (untuk testing performance)
flutter run --release

# Lihat semua devices yang tersedia
flutter devices
```

---

## 🧪 Testing

### Backend Testing

```bash
# Navigasi ke backend folder
cd backend

# Aktifkan virtual environment
venv\Scripts\activate  # Windows
source venv/bin/activate  # Linux/Mac

# Jalankan semua tests
pytest

# Jalankan dengan verbose output
pytest -v

# Test file tertentu
pytest tests/test_detect.py -v

# Test dengan coverage
pytest --cov=app tests/
```

**Test Files yang Tersedia:**

- `tests/test_detect.py` - API endpoint tests
- `tests/test_health.py` - Health check tests
- `tests/conftest.py` - Pytest fixtures dan configuration

### Flutter Testing

```bash
# Jalankan unit & widget tests
flutter test

# Test file tertentu
flutter test test/models/detection_result_test.dart

# Dengan verbose output
flutter test -v

# Dengan coverage
flutter test --coverage
```

---

## 📱 Mobile App Deployment

### Android Deployment

#### 1. **Setup Signing Key**

```bash
# Generate keystore (jalankan sekali saja)
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Atau di Windows:
keytool -genkey -v -keystore C:\Users\<username>\key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

#### 2. **Konfigurasi Signing di Android**

File: `android/key.properties` (buat baru)

```properties
storePassword=<password-dari-keytool>
keyPassword=<password-dari-keytool>
keyAlias=upload
storeFile=<path-ke-key.jks>
```

File: `android/app/build.gradle.kts` (sudah dikonfigurasi)

```kotlin
signingConfigs {
    release {
        keyAlias = keystoreProperties['keyAlias']
        keyPassword = keystoreProperties['keyPassword']
        storeFile = file(keystoreProperties['storeFile'])
        storePassword = keystoreProperties['storePassword']
    }
}
```

#### 3. **Build APK/AAB**

```bash
# Build APK (dapat dijalankan langsung di device)
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk

# Build App Bundle (untuk Google Play Store)
flutter build appbundle --release

# Output: build/app/outputs/bundle/release/app-release.aab
```

#### 4. **Install APK ke Device**

```bash
# Langsung dari Flutter
flutter install

# Atau manual dengan adb
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

#### 5. **Upload ke Google Play Store**

1. Daftar di [Google Play Console](https://play.google.com/console)
2. Buat aplikasi baru
3. Upload `app-release.aab` ke Production track
4. Isi informasi app (deskripsi, screenshot, rating)
5. Submit untuk review

### iOS Deployment

#### 1. **Setup Apple Developer Account**

- Buat akun di [Apple Developer](https://developer.apple.com)
- Enroll di Developer Program
- Setup certificate signing

#### 2. **Konfigurasi iOS**

```bash
# Update iOS deployment target
open ios/Podfile
# Ubah: platform :ios, '13.0' (minimal untuk camera plugin)
```

#### 3. **Build untuk iOS**

```bash
# Build release build
flutter build ios --release

# Atau gunakan Xcode
open ios/Runner.xcworkspace
# Pilih Runner project
# Set Build Configuration ke Release
# Build untuk generic iOS device
```

#### 4. **Upload ke App Store**

1. Daftar di [App Store Connect](https://appstoreconnect.apple.com)
2. Buat aplikasi baru
3. Buat version baru
4. Upload build via Xcode atau Transporter
5. Isi app information dan pricing
6. Submit untuk review

### Web Deployment

```bash
# Build web app
flutter build web --release

# Output di: build/web/

# Deploy ke hosting (contoh Firebase)
firebase deploy --only hosting
```

---

## 🖥️ Backend Deployment

### Option 1: Heroku (Gratis/Paid)

```bash
# 1. Install Heroku CLI
# Download dari: https://devcenter.heroku.com/articles/heroku-cli

# 2. Login ke Heroku
heroku login

# 3. Buat aplikasi baru
heroku create nama-aplikasi-anda

# 4. Deploy (dengan git push)
git push heroku main

# 5. Lihat logs
heroku logs --tail

# 6. Buka aplikasi
heroku open
```

**File yang diperlukan:**

- ✅ `Dockerfile` - sudah ada
- ✅ `heroku.yml` - perlu dibuat (see below)
- ✅ `requirements.txt` - sudah ada

File: `heroku.yml`

```yaml
build:
  docker:
    web: Dockerfile
run:
  web: uvicorn app.main:app --host 0.0.0.0 --port $PORT
```

### Option 2: Railway (Modern, Mudah)

```bash
# 1. Daftar di railway.app
# 2. Connect GitHub repo
# 3. Create new project
# 4. Railway akan auto-detect dan deploy

# Config di Railway dashboard:
# - Set PORT env variable ke 8000
# - Set required env variables (ROBOFLOW_API_KEY, dll)
```

### Option 3: Docker + Server Sendiri (VPS/Cloud)

#### Gunakan DigitalOcean, AWS, Azure, atau VPS apapun:

```bash
# 1. Login ke server
ssh user@your-server.com

# 2. Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 3. Clone project
git clone <repo-url>
cd roboflow/backend

# 4. Build Docker image
docker build -t fruit-quality-api .

# 5. Jalankan container
docker run -d \
  -p 8000:8000 \
  -e ROBOFLOW_API_KEY=your-key \
  -e ROBOFLOW_WORKSPACE=your-workspace \
  --name fruit-api \
  fruit-quality-api

# 6. Check status
docker logs fruit-api

# 7. Setup reverse proxy (nginx)
sudo apt install nginx
# ... konfigurasi nginx untuk proxy ke localhost:8000
```

### Option 4: Docker Compose (Multiple Services)

File: `docker-compose.yml`

```yaml
version: "3.8"

services:
  api:
    build: ./backend
    ports:
      - "8000:8000"
    environment:
      - ROBOFLOW_API_KEY=${ROBOFLOW_API_KEY}
      - ROBOFLOW_WORKSPACE=${ROBOFLOW_WORKSPACE}
      - USE_ROBOFLOW_WORKFLOW=true
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/api/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
    depends_on:
      - api
```

Jalankan:

```bash
docker-compose up -d
```

---

## ✅ Production Checklist

Sebelum deploy ke production, pastikan:

### Backend

- [ ] API testing lokal OK (`pytest`)
- [ ] Environment variables dikonfigurasi
  - [ ] `ROBOFLOW_API_KEY` tersedia
  - [ ] `ROBOFLOW_WORKSPACE` dikonfigurasi
  - [ ] `USE_ROBOFLOW_WORKFLOW=true`
- [ ] CORS configuration benar
- [ ] Health check endpoint berfungsi
- [ ] Database/storage setup (jika ada)
- [ ] Monitoring & logging configured
- [ ] SSL/HTTPS configured
- [ ] Rate limiting configured

### Mobile App

- [ ] `flutter test` semua passing
- [ ] `flutter analyze` clean (no errors)
- [ ] Build APK/AAB successful
- [ ] Tested di minimal 2 devices
- [ ] API endpoint updated (bukan localhost)
- [ ] Dark/Light theme works correctly
- [ ] All permissions requested properly
- [ ] Version number updated (`pubspec.yaml`)
- [ ] Store listing info complete
- [ ] Privacy policy ready

### General

- [ ] HTTPS/SSL certificates valid
- [ ] Backup strategy implemented
- [ ] Monitoring alerts configured
- [ ] Error logging setup
- [ ] Performance monitoring enabled
- [ ] Documentation updated
- [ ] Rollback plan defined

---

## 🔧 Environment Variables

### Backend `.env` File

```bash
# API Configuration
PORT=8000
HOST=0.0.0.0

# Roboflow Configuration
ROBOFLOW_API_KEY=your-api-key-here
ROBOFLOW_WORKSPACE=your-workspace
ROBOFLOW_WORKFLOW_NAME=Detect and Classify
USE_ROBOFLOW_WORKFLOW=true

# Model Configuration
MODEL_TYPE=roboflow  # atau 'dummy' untuk testing

# CORS
ALLOWED_ORIGINS=["http://localhost:8000", "http://10.0.2.2:8000", "https://yourdomain.com"]

# File Upload
MAX_FILE_SIZE=5242880  # 5MB in bytes
ALLOWED_EXTENSIONS=["jpg", "jpeg", "png", "webp"]
```

### Flutter Configuration

Update di: `lib/services/detection_service.dart`

```dart
static const String apiBaseUrl = 'https://your-api-domain.com';
// Development:
// static const String apiBaseUrl = 'http://10.0.2.2:8000';
```

---

## 🐛 Troubleshooting

### Backend Issues

#### "ModuleNotFoundError: No module named 'fastapi'"

```bash
# Solution: Install requirements
pip install -r requirements.txt
```

#### "Address already in use :8000"

```bash
# Solution 1: Gunakan port berbeda
uvicorn app.main:app --port 8001

# Solution 2: Kill process di port 8000
# Windows:
netstat -ano | findstr :8000
taskkill /PID <PID> /F

# Linux/Mac:
lsof -ti:8000 | xargs kill -9
```

#### "CORS error saat Flutter call API"

```python
# Pastikan di app/main.py:
allow_origins=[
    "http://10.0.2.2:8000",  # Android emulator
    "http://127.0.0.1:*",     # iOS simulator
    "http://localhost:*",
    "https://yourdomain.com"  # Production domain
]
```

#### "Roboflow API key invalid"

```bash
# 1. Verifikasi API key di dashboard Roboflow
# 2. Pastikan workflow "Detect and Classify" published
# 3. Update .env dengan key yang benar
# 4. Test dengan curl:
curl -X POST https://detect.roboflow.com/workflows/your-workspace/Detect%20and%20Classify \
  -H "Content-Type: image/jpeg" \
  -d @test-image.jpg \
  -G --data-urlencode api_key=YOUR_API_KEY
```

### Flutter Issues

#### "Cannot find device or emulator"

```bash
# Solution 1: List available devices
flutter devices

# Solution 2: Launch Android emulator
flutter emulators --launch Pixel_4_API_30

# Solution 3: Jalankan di connected device
flutter run -d <device_id>
```

#### "API connection refused"

```dart
// Pastikan menggunakan IP yang benar:
// - Local: http://127.0.0.1:8000
// - Emulator: http://10.0.2.2:8000
// - Physical device: http://192.168.x.x:8000 (IP mesin development)
```

#### "Camera permission denied"

```bash
# Android: Update AndroidManifest.xml (sudah ada)
# iOS: Update Info.plist dengan NSCameraUsageDescription

# Test permissions:
flutter run -v
```

### Deployment Issues

#### "Docker build failed"

```bash
# Solution: Build dengan verbose
docker build -t fruit-quality-api . --no-cache -v

# Check Dockerfile syntax
docker build --no-cache .
```

#### "Heroku deployment timeout"

```bash
# Solution: Increase build timeout
heroku config:set BUILDPACK_TIMEOUT=3600

# Check build logs
heroku logs --tail --source=app
```

---

## 📚 Additional Resources

- [Flutter Deployment Guide](https://flutter.dev/docs/deployment)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Docker Documentation](https://docs.docker.com/)
- [Roboflow Workflow API](https://docs.roboflow.com/workflows)
- [Google Play Store Launch Guide](https://developer.android.com/distribute/play)
- [App Store Connect Guide](https://help.apple.com/app-store-connect/)

---

## 📞 Support

Jika mengalami masalah:

1. Cek [QUICK_REFERENCE.md](QUICK_REFERENCE.md) untuk quick answers
2. Lihat [README.md](README.md) untuk overview project
3. Check backend [README.md](backend/README.md) untuk API docs
4. Review logs dengan verbose flag (`-v`, `--log-level debug`)
5. Test dengan `curl` atau Postman sebelum deploy

---

**Status**: ✅ Production Ready  
**Last Updated**: January 8, 2026
