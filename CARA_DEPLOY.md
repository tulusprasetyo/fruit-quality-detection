# 📱 CARA DEPLOY PROJECT INI

**Aplikasi Deteksi Kualitas Buah** - Flutter + FastAPI

---

## 🚀 Cara Cepat (5 Menit)

### 1️⃣ **Jalankan Backend API**

```bash
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

✅ API siap di: **http://localhost:8000**  
📚 Test API: **http://localhost:8000/docs**

### 2️⃣ **Jalankan Flutter App**

```bash
# Di terminal baru
flutter pub get
flutter run
```

✅ App siap di emulator/device

---

## 📱 Deploy ke Smartphone

### **Android - Google Play Store**

#### A. Persiapan (1x saja)

```bash
# 1. Buat signing key
keytool -genkey -v -keystore key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# 2. Simpan file key.jks di directory aman
# Catat password dengan aman!
```

#### B. Konfigurasi Flutter

File: `android/key.properties` (buat baru)

```properties
storePassword=PASSWORD_KAMU
keyPassword=PASSWORD_KAMU
keyAlias=upload
storeFile=../../key.jks
```

#### C. Build & Upload

```bash
# Build aplikasi untuk Play Store
flutter build appbundle --release
# Hasilnya: build/app/outputs/bundle/release/app-release.aab

# Atau Build APK untuk testing manual
flutter build apk --release
# Hasilnya: build/app/outputs/flutter-apk/app-release.apk
```

**Upload ke Google Play:**

1. Buka https://play.google.com/console
2. Daftar/Login
3. Buat aplikasi baru
4. Upload file `.aab` ke "Production" track
5. Isi deskripsi, screenshot, dan kirim untuk review
6. Tunggu approval (1-3 hari)

### **iOS - App Store** (Hanya di Mac)

```bash
# 1. Buat Apple Developer Account di developer.apple.com
# 2. Setup certificates di Xcode

# 3. Build untuk iOS
flutter build ios --release

# 4. Upload via Transporter atau Xcode
open ios/Runner.xcworkspace
# Setup signing di Xcode → Upload ke App Store
```

### **Testing APK di Device Android**

```bash
# Build APK
flutter build apk --release

# Install langsung
flutter install

# Atau install manual
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

---

## 🖥️ Deploy Backend API ke Cloud

### **Option 1: Railway.app (Paling Mudah)**

1. Buka https://railway.app
2. Login dengan GitHub
3. Klik "New Project" → "Deploy from GitHub"
4. Pilih repository roboflow
5. Set environment variables:
   ```
   ROBOFLOW_API_KEY = your-api-key
   ROBOFLOW_WORKSPACE = your-workspace
   USE_ROBOFLOW_WORKFLOW = true
   ```
6. Deploy! ✅

**Akses API:** `https://railway-project-name.railway.app`

### **Option 2: Heroku**

```bash
# 1. Install Heroku CLI
# https://devcenter.heroku.com/articles/heroku-cli

# 2. Login & deploy
heroku login
heroku create nama-app-anda
git push heroku main

# 3. Set environment variables
heroku config:set ROBOFLOW_API_KEY=your-key
heroku config:set ROBOFLOW_WORKSPACE=your-workspace
heroku config:set USE_ROBOFLOW_WORKFLOW=true

# 4. Check status
heroku logs --tail

# 5. Buka: https://nama-app-anda.herokuapp.com
```

### **Option 3: Docker + VPS Sendiri**

```bash
# 1. Login ke VPS (DigitalOcean, AWS, Linode, dll)
ssh user@your-server.com

# 2. Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 3. Clone project & deploy
git clone <repo-url>
cd roboflow

# 4. Build & run
docker build -t fruit-api backend/
docker run -d -p 8000:8000 \
  -e ROBOFLOW_API_KEY=your-key \
  -e ROBOFLOW_WORKSPACE=your-workspace \
  fruit-api

# 5. Setup domain & SSL (nginx)
```

---

## 🔐 Environment Variables

Sebelum deploy, pastikan file `.env` di backend sudah ada:

```bash
# backend/.env
ROBOFLOW_API_KEY=3a9NbVTSQxtUE07gyFNt
ROBOFLOW_WORKSPACE=tulus-prasetyo-9nvot
ROBOFLOW_WORKFLOW_NAME=Detect and Classify
USE_ROBOFLOW_WORKFLOW=true
MODEL_TYPE=roboflow
PORT=8000
```

---

## 🔗 Update API Endpoint di Flutter

Setelah deploy backend, update URL di Flutter:

File: `lib/services/detection_service.dart`

```dart
// Dari:
static const String apiBaseUrl = 'http://localhost:8000';

// Menjadi (production):
static const String apiBaseUrl = 'https://fruit-api.railway.app';
// atau
static const String apiBaseUrl = 'https://nama-app-anda.herokuapp.com';
```

---

## ✅ Checklist Sebelum Deploy Production

### Backend

- [ ] Test API lokal: `pytest` (semua passing)
- [ ] ROBOFLOW_API_KEY valid dan dikonfigurasi
- [ ] Health check berfungsi: `curl http://localhost:8000/api/health`
- [ ] CORS dikonfigurasi dengan domain production

### Flutter App

- [ ] `flutter test` semua passing
- [ ] `flutter analyze` clean (tanpa error)
- [ ] API endpoint sudah update ke production URL
- [ ] Test di real device minimal 2x
- [ ] Version number updated di `pubspec.yaml`
- [ ] Build berhasil: `flutter build apk --release`

### General

- [ ] Domain/URL production sudah siap
- [ ] SSL/HTTPS certificate configured
- [ ] Database backup plan ready
- [ ] Error logging & monitoring enabled

---

## 🧪 Testing Sebelum Deploy

### Test Backend API

```bash
# Terminal 1: Jalankan server
cd backend
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Terminal 2: Test dengan curl
curl -X POST http://localhost:8000/api/detect \
  -H "Content-Type: multipart/form-data" \
  -F "file=@test-image.jpg"

# Atau buka di browser: http://localhost:8000/docs
# (Swagger UI untuk test interaktif)
```

### Test Flutter App

```bash
# Jalankan tests
flutter test

# Jalankan di emulator
flutter run

# Jalankan di real device
flutter run -d <device_id>

# Build release APK untuk testing
flutter build apk --release
```

---

## 🚨 Troubleshooting

### API tidak bisa diakses dari Flutter

```
❌ Error: Failed to connect to API
✅ Solution:
   - Emulator: gunakan http://10.0.2.2:8000
   - Device: gunakan IP mesin (mis: http://192.168.1.100:8000)
   - Production: update URL di detection_service.dart
```

### Port 8000 sudah dipakai

```bash
# Cari process yang pakai port 8000
netstat -ano | findstr :8000

# Kill process (Windows)
taskkill /PID <PID> /F

# Atau gunakan port berbeda
uvicorn app.main:app --port 8001
```

### Build APK gagal

```bash
# Clean & rebuild
flutter clean
flutter pub get
flutter build apk --release -v
```

### Roboflow API error

```
1. Verifikasi API key di dashboard.roboflow.com
2. Pastikan workflow "Detect and Classify" sudah published
3. Check quota/usage di Roboflow dashboard
4. Test dengan curl langsung ke Roboflow
```

---

## 📚 Dokumentasi Lengkap

- [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) - Panduan detail semua metode deployment
- [backend/README.md](backend/README.md) - Dokumentasi API & setup backend
- [README.md](README.md) - Overview project
- [QUICK_REFERENCE.md](QUICK_REFERENCE.md) - Quick answers

---

## 🎯 Ringkasan

| Komponen        | Cara Deploy                                   |
| --------------- | --------------------------------------------- |
| **Backend API** | Railway/Heroku/Docker                         |
| **Android App** | Google Play Store (`flutter build appbundle`) |
| **iOS App**     | App Store (memerlukan Mac)                    |
| **Web**         | Firebase/Vercel/Netlify                       |

---

**Status**: ✅ Siap Deploy  
**Dibuat**: January 8, 2026
