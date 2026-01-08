# 🔧 DEPLOYMENT COMMAND REFERENCE

**Copy-paste ready commands untuk deployment project.**

---

## 📌 Table of Contents

1. [Backend Setup](#backend-setup)
2. [Flutter Setup](#flutter-setup)
3. [Testing](#testing)
4. [Building](#building)
5. [Deployment](#deployment)
6. [Troubleshooting](#troubleshooting)

---

## 🖥️ Backend Setup

### Windows

```powershell
# Navigate to project
cd backend

# Create virtual environment
python -m venv venv

# Activate virtual environment
venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Run development server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Run tests
pytest -v

# Run with different port
uvicorn app.main:app --reload --host 0.0.0.0 --port 8001
```

### Linux / Mac

```bash
# Navigate to project
cd backend

# Create virtual environment
python3 -m venv venv

# Activate virtual environment
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run development server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Run tests
pytest -v

# Deactivate when done
deactivate
```

### Check if Backend is Running

```bash
# In a new terminal
curl http://localhost:8000/api/health

# Expected response
# {"status":"ok"}
```

---

## 📱 Flutter Setup

### Get Dependencies

```bash
# From project root
flutter pub get

# Update dependencies
flutter pub upgrade

# Get specific package
flutter pub add package_name
```

### List Devices

```bash
flutter devices

# Or specific device
flutter devices --verbose
```

---

## 🧪 Testing

### Run All Tests

```bash
# Backend
cd backend
pytest

# Flutter
flutter test

# Flutter with verbose
flutter test -v

# Flutter specific test file
flutter test test/models/detection_result_test.dart
```

### Check Code Quality

```bash
# Flutter analysis
flutter analyze

# Format Dart files
dart format .

# Lint Android code
cd android && ./gradlew lint
```

### Test Backend Health

```bash
# Check API is responding
curl http://localhost:8000/api/health

# Test detection endpoint with file
curl -X POST http://localhost:8000/api/detect \
  -H "Content-Type: multipart/form-data" \
  -F "file=@path/to/image.jpg"

# Or using PowerShell
$FilePath = "path/to/image.jpg"
$Uri = "http://localhost:8000/api/detect"
$FileBytes = [System.IO.File]::ReadAllBytes($FilePath)
$FileStream = [System.IO.MemoryStream]::new($FileBytes)
$FileStream.Write($FileBytes, 0, $FileBytes.Length)
$FileStream.Seek(0, 0)

$Form = @{
    file = $FileStream
}
Invoke-RestMethod -Uri $Uri -Method Post -Form $Form
```

---

## 🏗️ Building

### Android

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release

# Specify output directory
flutter build apk --release -o my-release.apk

# Clean build
flutter clean
flutter build apk --release -v
```

### iOS (Mac only)

```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release

# For simulator
flutter build ios --release --simulator
```

### Web

```bash
# Build web app
flutter build web --release

# Output: build/web/
```

### Sign APK/AAB

```bash
# Generate key (one-time)
keytool -genkey -v -keystore key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload

# Or Windows (one line)
keytool -genkey -v -keystore key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Verify key was created
keytool -list -v -keystore key.jks -alias upload
```

---

## ☁️ Deployment

### Backend - Railway

```bash
# Prerequisites:
# 1. Daftar di https://railway.app
# 2. Connect GitHub account
# 3. Select repository

# From project root, if using GitHub:
# Just push to main branch
git push

# Railway akan auto-deploy dari Dockerfile
# Set environment variables di Railway dashboard:
# ROBOFLOW_API_KEY=your-key
# ROBOFLOW_WORKSPACE=your-workspace
# USE_ROBOFLOW_WORKFLOW=true
```

### Backend - Heroku

```bash
# Install Heroku CLI
# https://devcenter.heroku.com/articles/heroku-cli

# Login
heroku login

# Create app
heroku create your-app-name

# View created apps
heroku apps

# Set environment variables
heroku config:set ROBOFLOW_API_KEY=your-key
heroku config:set ROBOFLOW_WORKSPACE=your-workspace
heroku config:set USE_ROBOFLOW_WORKFLOW=true

# View environment variables
heroku config

# Deploy
git push heroku main

# View logs
heroku logs --tail

# Stop app
heroku dyos:stop

# Delete app
heroku apps:destroy your-app-name
```

### Backend - Docker

```bash
# Build Docker image
docker build -t fruit-quality-api backend/

# Run container
docker run -d -p 8000:8000 \
  -e ROBOFLOW_API_KEY=your-key \
  -e ROBOFLOW_WORKSPACE=your-workspace \
  --name fruit-api \
  fruit-quality-api

# View logs
docker logs fruit-api

# View running containers
docker ps

# Stop container
docker stop fruit-api

# Remove container
docker rm fruit-api

# View container details
docker inspect fruit-api

# Clean up
docker system prune -a
```

### Docker Compose

```bash
# Create docker-compose.yml if not exists
# Then run:

docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Rebuild and restart
docker-compose up -d --build
```

### Install App on Device

```bash
# Install APK from release build
adb install -r build/app/outputs/flutter-apk/app-release.apk

# Or from Flutter
flutter install

# Or find device ID and install
adb devices
adb -s <device-id> install -r <path-to-apk>

# Uninstall app
adb uninstall com.example.roboflow
```

---

## 🔧 Configuration Files

### Update API URL (Flutter)

File: `lib/services/detection_service.dart`

```dart
// Local development
static const String apiBaseUrl = 'http://localhost:8000';

// Emulator Android
static const String apiBaseUrl = 'http://10.0.2.2:8000';

// iOS Simulator
static const String apiBaseUrl = 'http://127.0.0.1:8000';

// Production (Railway)
static const String apiBaseUrl = 'https://your-railway-app.railway.app';

// Production (Heroku)
static const String apiBaseUrl = 'https://your-heroku-app.herokuapp.com';

// Production (Custom domain)
static const String apiBaseUrl = 'https://api.yourdomain.com';
```

### Backend .env

```bash
# Create file: backend/.env

ROBOFLOW_API_KEY=3a9NbVTSQxtUE07gyFNt
ROBOFLOW_WORKSPACE=tulus-prasetyo-9nvot
ROBOFLOW_WORKFLOW_NAME=Detect and Classify
USE_ROBOFLOW_WORKFLOW=true
MODEL_TYPE=roboflow
PORT=8000
HOST=0.0.0.0
MAX_FILE_SIZE=5242880
```

### Flutter pubspec.yaml Version Update

```yaml
version: 1.0.0+1
# Change to:
version: 1.0.1+2  # Increment for updates
```

---

## 🔍 Debugging & Monitoring

### View Flutter Logs

```bash
flutter logs

# With verbose output
flutter run -v

# Save logs to file
flutter logs > flutter-logs.txt
```

### View Backend Logs

```bash
# Local
# Logs display in same terminal where uvicorn is running

# Heroku
heroku logs --tail

# Railway
# View in dashboard under Deployments

# Docker
docker logs fruit-api -f
```

### Check Port is Open

```bash
# Windows
netstat -ano | findstr :8000

# Linux/Mac
lsof -i :8000

# Kill process using port (Windows)
taskkill /PID <PID> /F

# Kill process using port (Linux/Mac)
lsof -ti:8000 | xargs kill -9
```

### Network Troubleshooting

```bash
# Ping host (check if reachable)
ping 10.0.2.2
ping 127.0.0.1
ping your-api-domain.com

# Check DNS
nslookup your-api-domain.com
nslookup -type=A your-api-domain.com

# Test API endpoint
curl -v http://localhost:8000/api/health
curl -v https://your-api-domain.com/api/health

# With headers
curl -v -H "Content-Type: application/json" http://localhost:8000/api/health
```

---

## 🧹 Cleanup & Maintenance

### Flutter Cleanup

```bash
# Clean build artifacts
flutter clean

# Remove pub cache
flutter pub cache clean

# Remove .dart_tool
rm -r .dart_tool  # Linux/Mac
rmdir /s /q .dart_tool  # Windows

# Full reset
flutter clean
flutter pub get
flutter pub upgrade
```

### Backend Cleanup

```bash
# Remove virtual environment
rmdir /s venv  # Windows
rm -rf venv  # Linux/Mac

# Clear pip cache
pip cache purge

# Remove test artifacts
rm -rf build/
rm -rf dist/
rm -rf .pytest_cache/
rm -rf __pycache__/
rm -rf .coverage
```

### Git Cleanup

```bash
# Remove untracked files
git clean -fd

# Reset to last commit
git reset --hard HEAD

# Remove large files from history
git filter-branch --tree-filter 'find . -name "*.apk" -delete' -- --all

# Check what's tracked
git ls-files

# Check what's untracked
git clean -n
```

---

## 🚨 Emergency Commands

### If Everything Breaks

```bash
# Complete fresh start
flutter clean
rm -rf pubspec.lock
flutter pub get
flutter run

# Backend fresh start
rm -rf venv/
python -m venv venv
venv\Scripts\activate  # Windows or source venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

### Kill All Processes

```bash
# Kill Flutter
pkill flutter  # Linux/Mac
taskkill /F /IM flutter  # Windows

# Kill uvicorn
pkill uvicorn  # Linux/Mac
taskkill /F /IM python  # Windows (be careful)

# Kill emulator
adb emu kill
```

### Restart Emulator

```bash
flutter emulators --launch Pixel_4_API_30
# Or
adb devices
adb -s <emulator-id> emu kill
adb -s <emulator-id> emu start
```

---

## 📊 Performance Monitoring

### Flutter Performance

```bash
# Run with profile mode (closer to release)
flutter run --profile

# Or release mode
flutter run --release

# Check frames per second
# In app, press 'P' to toggle performance overlay
```

### Backend Performance

```bash
# Load test with Apache Bench
ab -n 1000 -c 10 http://localhost:8000/api/health

# Or with wrk
wrk -t12 -c400 -d30s http://localhost:8000/api/health

# Monitor resource usage
# Windows Task Manager or:
perfmon

# Linux:
top
htop
```

---

## 🎓 Useful Links

```
Flutter:
- https://flutter.dev/docs
- https://pub.dev (package search)

FastAPI:
- https://fastapi.tiangolo.com/
- https://docs.pydantic.dev

Deployment:
- https://railway.app
- https://www.heroku.com
- https://docker.com

App Stores:
- https://play.google.com/console
- https://appstoreconnect.apple.com

AI/ML:
- https://roboflow.com
- https://docs.roboflow.com
```

---

**Status**: ✅ Command Reference Complete  
**Last Updated**: January 8, 2026

---

## 💡 Pro Tips

```
1. Always test locally before deploying
2. Keep API URL in a config file, not hardcoded
3. Use environment variables for sensitive data
4. Check logs immediately after deployment
5. Version control everything except secrets
6. Backup before major changes
7. Test on real device, not just emulator
8. Monitor app store ratings after release
9. Keep dependency versions documented
10. Have a rollback plan
```
