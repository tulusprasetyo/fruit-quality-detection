# 🚀 DEPLOYMENT - RINGKASAN CEPAT

**Panduan super ringkas dalam 1 halaman.**

---

## ⏱️ 5 Menit Setup

### 1️⃣ Jalankan Backend

```bash
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

✅ **API ready**: http://localhost:8000/docs

### 2️⃣ Jalankan App

```bash
flutter pub get
flutter run
```

✅ **App ready**: Running on emulator/device

---

## 📱 Deploy ke Play Store

### Step 1: Setup Signing Key (1x)

```bash
keytool -genkey -v -keystore key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Save password!

### Step 2: Create `android/key.properties`

```properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=upload
storeFile=../../key.jks
```

### Step 3: Build App Bundle

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### Step 4: Upload to Play Store

1. Go: https://play.google.com/console
2. Create app
3. Upload `.aab` file
4. Fill info
5. Submit → Approve in 1-3 days

---

## 🖥️ Deploy Backend ke Cloud

### Option A: Railway (Easiest)

```
1. Go: https://railway.app
2. Login with GitHub
3. Connect repository
4. Set env variables
5. Deploy! ✅
```

**Env variables:**

```
ROBOFLOW_API_KEY=your-key
ROBOFLOW_WORKSPACE=your-workspace
USE_ROBOFLOW_WORKFLOW=true
```

### Option B: Heroku

```bash
heroku login
heroku create app-name
git push heroku main
heroku config:set ROBOFLOW_API_KEY=your-key
heroku config:set ROBOFLOW_WORKSPACE=your-workspace
heroku config:set USE_ROBOFLOW_WORKFLOW=true
```

### Option C: Docker

```bash
docker build -t fruit-api backend/
docker run -d -p 8000:8000 \
  -e ROBOFLOW_API_KEY=your-key \
  -e ROBOFLOW_WORKSPACE=your-workspace \
  fruit-api
```

---

## 🔗 Update Flutter untuk Production

Edit: `lib/services/detection_service.dart`

```dart
// Change from:
static const String apiBaseUrl = 'http://localhost:8000';

// To:
static const String apiBaseUrl = 'https://your-production-url.com';
```

Rebuild:

```bash
flutter clean
flutter build appbundle --release
```

---

## ✅ Pre-Deploy Checklist

**Backend:**

- [ ] `pytest` passing
- [ ] API health check working
- [ ] Env variables ready
- [ ] Dockerfile exists

**Flutter:**

- [ ] `flutter test` passing
- [ ] `flutter analyze` clean
- [ ] Tested on real device
- [ ] Version number updated

**General:**

- [ ] Documentation ready
- [ ] Privacy policy ready
- [ ] Support email ready

---

## 🎯 Timeline

```
Day 1: Setup local + build + upload (2-3 hours)
Days 2-3: Play Store review (1-3 days)
Day 1 (parallel): Deploy backend (30 min)
Day 3-4: Live! ✅
```

---

## 🔧 Emergency Commands

```bash
# Port already in use
netstat -ano | findstr :8000
taskkill /PID <PID> /F

# Fresh start
flutter clean
flutter pub get
rm -rf backend/venv
python -m venv backend/venv

# Check if API running
curl http://localhost:8000/api/health
```

---

## 📚 Dokumentasi Lengkap

- **Beginner**: [CARA_DEPLOY.md](CARA_DEPLOY.md)
- **Visual**: [VISUAL_DEPLOYMENT_GUIDE.md](VISUAL_DEPLOYMENT_GUIDE.md)
- **Checklist**: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)
- **Commands**: [DEPLOYMENT_COMMANDS.md](DEPLOYMENT_COMMANDS.md)
- **Full**: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
- **Index**: [DEPLOYMENT_DOCUMENTATION_INDEX.md](DEPLOYMENT_DOCUMENTATION_INDEX.md)

---

## 🎓 Recommended Order

```
1. Read this file (5 min)
2. Read: CARA_DEPLOY.md (15 min)
3. Read: VISUAL_DEPLOYMENT_GUIDE.md (20 min)
4. Reference: DEPLOYMENT_CHECKLIST.md (as needed)
5. Copy commands from: DEPLOYMENT_COMMANDS.md
6. Deploy!
```

---

**Status**: ✅ Ready to Deploy  
**Last Updated**: January 8, 2026

Next: Open [CARA_DEPLOY.md](CARA_DEPLOY.md) for detailed guide!
