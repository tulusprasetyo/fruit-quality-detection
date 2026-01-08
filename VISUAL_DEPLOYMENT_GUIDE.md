# 🎬 VISUAL DEPLOYMENT GUIDE - Step by Step

Panduan deployment dengan screenshot dan langkah-langkah visual.

---

## 📋 Daftar Isi

1. [Backend Setup Lokal](#backend-setup-lokal)
2. [Flutter Setup & Testing](#flutter-setup--testing)
3. [Build Android APK](#build-android-apk)
4. [Deploy ke Play Store](#deploy-ke-play-store)
5. [Deploy Backend ke Cloud](#deploy-backend-ke-cloud)

---

## 🖥️ Backend Setup Lokal

### Step 1: Buka Terminal & Navigate ke Backend

```
📂 File Explorer / Terminal
   └─ Navigate ke: C:\flutter\project\roboflow
   └─ Buka PowerShell / CMD
```

```powershell
cd backend
```

**Hasil yang diharapkan:**

```
C:\flutter\project\roboflow\backend>
```

### Step 2: Buat Virtual Environment Python

```powershell
python -m venv venv
```

**Proses:**

```
Creating virtual environment...
✅ venv folder created
```

### Step 3: Aktifkan Virtual Environment

```powershell
venv\Scripts\activate
```

**Hasil yang diharapkan:**

```
(venv) C:\flutter\project\roboflow\backend>
```

> 💡 Perhatikan `(venv)` di depan - ini menandakan virtual env aktif

### Step 4: Install Dependencies

```powershell
pip install -r requirements.txt
```

**Hasil yang diharapkan:**

```
Collecting fastapi==0.104.1
Collecting uvicorn==0.24.0
...
Successfully installed fastapi-0.104.1 uvicorn-0.24.0 ... (13 packages)
```

### Step 5: Jalankan Server Backend

```powershell
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

**Hasil yang diharapkan:**

```
INFO:     Uvicorn running on http://0.0.0.0:8000
INFO:     Application startup complete
```

✅ **Backend ready!** API berjalan di `http://localhost:8000`

### Step 6: Test API (Optional)

Buka browser → http://localhost:8000/docs

```
📊 Swagger UI akan muncul
├─ Pilih POST /api/detect
├─ Klik "Try it out"
├─ Upload test image
└─ Klik "Execute"
```

---

## 📱 Flutter Setup & Testing

### Step 1: Buka Terminal Baru

Jangan tutup terminal backend! Buka terminal baru di root project:

```powershell
cd C:\flutter\project\roboflow
flutter pub get
```

**Hasil yang diharapkan:**

```
Running "flutter pub get" in roboflow...
✓ Got dependencies
```

### Step 2: List Available Devices

```powershell
flutter devices
```

**Output Example:**

```
2 connected devices:

Android SDK built for x86 (mobile)           • emulator-5554     • android-x86    • Android 12
Chrome (web)                                 • chrome            • web            • chrome
```

### Step 3: Jalankan App di Emulator

```powershell
# Opsi 1: Auto-select device
flutter run

# Opsi 2: Pilih device tertentu
flutter run -d emulator-5554
```

**Progress yang terlihat:**

```
Launching lib/main.dart on Android SDK built for x86 in debug mode...
✓ Built build/app/outputs/flutter-apk/app-debug.apk
Installing and launching...
✓ Installed build/app/outputs/flutter-apk/app-debug.apk
Launching lib/main.dart on emulator...
✓ Application successfully started
```

✅ **Aplikasi berjalan di emulator!**

### Step 4: Test Hot Reload

Ubah file `lib/main.dart` (edit warna misalnya):

```dart
const appColor = Color(0xFF1E88E5); // Ganti ke warna lain
```

Simpan file (Ctrl+S) → Aplikasi auto-update di emulator

💡 **Hot Reload** = update tanpa restart app (sangat cepat)

---

## 📦 Build Android APK

APK = file instalasi untuk Android (seperti .exe untuk Windows)

### Step 1: Build Release APK

```powershell
flutter build apk --release
```

**Progress:**

```
Building APK...
✓ Built build/app/outputs/flutter-apk/app-release.apk
```

**Hasilnya:**

```
File: build/app/outputs/flutter-apk/app-release.apk
Size: ~40-50 MB
```

### Step 2: Transfer ke Android Device (Opsional)

```powershell
# Jika punya Android device fisik, connect via USB

flutter install

# Atau manual dengan adb
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

**Hasil:**

```
Installing app-release.apk...
✓ App installed successfully
```

### Step 3: Verifikasi App

Device/Emulator → Lihat app di home screen → Buka app

✅ **APK berhasil dibuild dan terinstall!**

---

## 🎮 Deploy ke Google Play Store

Google Play = "App Store" untuk Android

### Step 1: Persiapan Signing Key (1x saja)

```powershell
# Generate signing key
keytool -genkey -v -keystore key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Akan minta input:**

```
Enter keystore password: [ketik password aman, mis: "MySecurePass123"]
Re-enter new password: [ulangi password]
What is your first and last name? [mis: John Doe]
What is the name of your organizational unit? [mis: Development]
What is the name of your organization? [mis: Fruit Quality Co]
What is the name of your City or Locality? [mis: Jakarta]
What is the name of your State or Province? [mis: DKI Jakarta]
What is the two-letter country code for this location? [mis: ID]
Is CN=... correct? [yes]
```

**Hasil:**

```
Generating 2,048 bit RSA key pair and self-signed certificate...
✓ Created key.jks (simpan file ini dengan aman!)
```

💡 **PENTING**: Catat password ini! Jangan sampai lupa.

### Step 2: Konfigurasi Android Signing

Buat file: `android/key.properties`

```properties
storePassword=MySecurePass123
keyPassword=MySecurePass123
keyAlias=upload
storeFile=../../key.jks
```

### Step 3: Build App Bundle

App Bundle = format resmi untuk Play Store (lebih kecil dari APK)

```powershell
flutter build appbundle --release
```

**Hasil:**

```
✓ Built build/app/outputs/bundle/release/app-release.aab
```

### Step 4: Register Google Play Developer Account

```
1. Buka: https://play.google.com/console
2. Klik "Create application"
3. Isi nama aplikasi: "Fruit Quality Detection"
4. Isi kategori: Food & Drink / Tools
5. Bayar registrasi: $25 (sekali saja)
```

### Step 5: Upload ke Play Store

```
1. Google Play Console → App Anda
2. Tarik ke bawah, cari "Release"
3. Klik "Create new release" → "Production"
4. Klik "Upload"
5. Pilih file: build/app/outputs/bundle/release/app-release.aab
6. Tunggu upload selesai (~1-2 menit)
```

### Step 6: Isi App Information

```
📝 App Title: "Fruit Quality Detection"
📝 Short Description: "AI-powered fruit quality detection app"
📝 Full Description:
   Aplikasi untuk mendeteksi kualitas buah menggunakan AI/ML.
   Ambil foto buah dan dapatkan hasil deteksi real-time.

🖼️ Screenshots: Upload 4-8 screenshot (landscape/portrait)
🖼️ Icon: Upload icon (512x512 PNG)
🎥 Video Preview: (opsional)
```

### Step 7: Set Rating & Content

```
📋 Content Rating: Isi questionnaire
💰 Pricing: Free
🌍 Distribution: Pilih negara/region
```

### Step 8: Submit untuk Review

```
1. Review semua informasi
2. Klik "Submit for review"
3. Tunggu approval: 1-3 hari
4. Notification akan dikirim ke email
```

**Status yang akan terlihat:**

```
- Pending review (1-3 hari)
- Approved ✅
- Live on Google Play
```

---

## 🚀 Deploy Backend ke Cloud

### Option A: Railway (Paling Mudah)

#### Step 1: Register & Login

```
1. Buka: https://railway.app
2. Klik "Sign Up with GitHub"
3. Authorize railway.app
4. Klik "New Project"
```

#### Step 2: Deploy dari GitHub

```
1. Pilih "Deploy from GitHub"
2. Pilih repository "roboflow"
3. Railway auto-detect Dockerfile
4. Klik "Deploy"
```

**Progress yang terlihat:**

```
Cloning repository...
Building Docker image...
Deploying...
✅ Deployment successful
```

#### Step 3: Set Environment Variables

```
Dashboard → Variables → Add Variable
```

Tambahkan:

```
ROBOFLOW_API_KEY = 3a9NbVTSQxtUE07gyFNt
ROBOFLOW_WORKSPACE = tulus-prasetyo-9nvot
USE_ROBOFLOW_WORKFLOW = true
```

**Hasil:**

```
✅ Domain: https://roboflow-prod-xyz.railway.app
```

#### Step 4: Test Deployment

Buka: https://roboflow-prod-xyz.railway.app/docs

Jika Swagger UI muncul → Backend berhasil deploy! ✅

---

### Option B: Heroku (Tradisional)

#### Step 1: Install Heroku CLI

```
1. Download dari: https://devcenter.heroku.com/articles/heroku-cli
2. Install & restart terminal
```

#### Step 2: Login Heroku

```powershell
heroku login
```

Browser akan membuka → Login dengan akun Heroku

#### Step 3: Create App

```powershell
heroku create fruit-quality-api
```

**Hasil:**

```
Creating fruit-quality-api... done
https://fruit-quality-api.herokuapp.com/
```

#### Step 4: Deploy

```powershell
git push heroku main
```

**Progress:**

```
Counting objects...
Compressing objects...
...
⬢ Build succeeded!
⬢ Releasing...
✅ Deployed to https://fruit-quality-api.herokuapp.com
```

#### Step 5: Set Environment Variables

```powershell
heroku config:set ROBOFLOW_API_KEY=3a9NbVTSQxtUE07gyFNt
heroku config:set ROBOFLOW_WORKSPACE=tulus-prasetyo-9nvot
heroku config:set USE_ROBOFLOW_WORKFLOW=true
```

#### Step 6: Test

```
Buka: https://fruit-quality-api.herokuapp.com/docs
Lihat Swagger UI → Backend berhasil! ✅
```

---

## 🔗 Update Flutter untuk Production

Setelah backend deploy, update URL di Flutter:

File: `lib/services/detection_service.dart`

**DARI:**

```dart
static const String apiBaseUrl = 'http://localhost:8000';
```

**MENJADI:**

```dart
// Railway
static const String apiBaseUrl = 'https://roboflow-prod-xyz.railway.app';

// atau Heroku
static const String apiBaseUrl = 'https://fruit-quality-api.herokuapp.com';
```

Rebuild APK:

```powershell
flutter clean
flutter build apk --release
```

---

## ✨ Hasil Akhir

```
✅ Backend running di cloud
✅ Flutter app connected ke backend production
✅ App published di Google Play Store
✅ Ready untuk users!
```

---

## 🎯 Timeline Typical

```
Hari 1:
- Setup & testing lokal (1-2 jam)
- Build & upload Play Store (30 min)

Hari 2-3:
- Play Store review (1-3 hari)

Hari 2 (bersamaan):
- Deploy backend ke cloud (30 min)
- Update Flutter & test (1 jam)

Total: ~3-4 hari sampai live
```

---

## 📞 Jika Ada Masalah

| Problem                   | Solution                                        |
| ------------------------- | ----------------------------------------------- |
| Port 8000 sudah dipakai   | Gunakan: `uvicorn app.main:app --port 8001`     |
| Flutter tidak connect API | Update IP/domain di detection_service.dart      |
| Build APK gagal           | `flutter clean` → `flutter pub get` → rebuild   |
| Heroku deploy timeout     | `heroku config:set BUILDPACK_TIMEOUT=3600`      |
| Railway build gagal       | Check logs: Dashboard → Deployments → View logs |

---

**Status**: ✅ Siap Deploy  
**Dibuat**: January 8, 2026
