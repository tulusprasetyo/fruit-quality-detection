# ⚡ QUICK DEPLOYMENT CHECKLIST

**Checklist cepat untuk deployment project ke production.**

---

## 🎯 PRE-DEPLOYMENT (Sebelum Deploy)

### Backend Checklist

```
□ API tested locally: pip install -r requirements.txt OK
□ Backend running: uvicorn app.main:app --reload OK
□ API test successful: http://localhost:8000/docs OK
□ Environment variables ready:
  □ ROBOFLOW_API_KEY = ✓
  □ ROBOFLOW_WORKSPACE = ✓
  □ USE_ROBOFLOW_WORKFLOW = true ✓
  □ MODEL_TYPE = roboflow ✓
□ Database/files ready for production
□ Logging & monitoring configured
□ Error handling complete
```

### Flutter Checklist

```
□ flutter test: ALL PASSING
□ flutter analyze: CLEAN (no errors)
□ App tested di emulator
□ App tested di real device
□ Version number updated (pubspec.yaml)
□ API endpoint ready (not localhost)
□ build/apk/app-release.apk exists
□ build/app/outputs/bundle/release/app-release.aab exists
□ Dark/Light theme works
□ All permissions working
```

### General Checklist

```
□ Documentation updated
□ Privacy policy ready (untuk app store)
□ Terms of service ready
□ Support contact ready
□ Backup strategy defined
```

---

## 🚀 DEPLOYMENT OPTIONS

### 📱 Android - Google Play Store

```bash
# 1. Setup signing (one-time)
keytool -genkey -v -keystore key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# 2. Create android/key.properties
# storePassword=YOUR_PASSWORD
# keyPassword=YOUR_PASSWORD
# keyAlias=upload
# storeFile=../../key.jks

# 3. Build
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab

# 4. Upload to Play Store
# https://play.google.com/console
# - Upload .aab file
# - Fill app info
# - Submit for review
# - Wait 1-3 days
```

**Checklist Play Store Upload:**

```
□ Akun Google Play Developer terdaftar
□ Payment method linked
□ App name finalized
□ Category chosen
□ Rating questionnaire completed
□ Screenshots uploaded (minimum 4)
□ Icon uploaded (512x512)
□ Short description written
□ Full description written
□ Privacy policy URL added
□ Support email added
□ App reviewed & approved
```

### 🍎 iOS - App Store (Mac only)

```bash
# 1. Setup Apple Developer account
# https://developer.apple.com

# 2. Create certificates & provisioning profiles in Xcode

# 3. Build
flutter build ios --release

# 4. Upload via Transporter or Xcode
# https://appstoreconnect.apple.com
```

### 🖥️ Backend - Cloud Deployment

#### **Railway (Recommended - Easiest)**

```bash
# 1. Register https://railway.app
# 2. Connect GitHub
# 3. Select roboflow repo
# 4. Add environment variables
# 5. Deploy!

# Environment Variables to add:
# ROBOFLOW_API_KEY=...
# ROBOFLOW_WORKSPACE=...
# USE_ROBOFLOW_WORKFLOW=true
```

**Checklist Railway:**

```
□ GitHub account connected
□ Repository selected
□ Dockerfile detected
□ Environment variables added
□ Deployment successful
□ API health check: https://your-domain.com/api/health ✓
```

#### **Heroku Alternative**

```bash
heroku login
heroku create app-name
heroku config:set ROBOFLOW_API_KEY=...
git push heroku main
```

#### **Docker + VPS (Full Control)**

```bash
# On your VPS:
docker build -t fruit-api backend/
docker run -d -p 8000:8000 \
  -e ROBOFLOW_API_KEY=... \
  -e ROBOFLOW_WORKSPACE=... \
  fruit-api
```

---

## 🔗 POST-DEPLOYMENT

### Backend URL Update

File: `lib/services/detection_service.dart`

```dart
// CHANGE FROM:
static const String apiBaseUrl = 'http://localhost:8000';

// TO (Railway):
static const String apiBaseUrl = 'https://your-railway-app.railway.app';

// OR (Heroku):
static const String apiBaseUrl = 'https://your-app-name.herokuapp.com';
```

### Rebuild Flutter App

```bash
flutter clean
flutter pub get
flutter build apk --release
# OR
flutter build appbundle --release
```

### Re-upload to App Store

- Google Play: Upload new .aab file
- App Store: Upload via Transporter

---

## 📊 MONITORING POST-DEPLOYMENT

### Backend Monitoring

```bash
# Railway
Dashboard → Deployments → View logs

# Heroku
heroku logs --tail

# Docker/VPS
docker logs fruit-api -f
```

### Check Health

```bash
# API Health
curl https://your-api-domain.com/api/health

# Swagger UI
https://your-api-domain.com/docs
```

### Monitor App Store

```
Google Play Console → App Dashboard
- View crashes
- View ratings
- View user feedback

App Store Connect → Analytics
- Download stats
- User ratings
```

---

## 🆘 QUICK TROUBLESHOOTING

### API Connection Failed

```
❌ "Failed to connect to API"
✅ Fix: Update API URL in detection_service.dart
   - Emulator: http://10.0.2.2:8000
   - Device: http://COMPUTER_IP:8000
   - Production: https://your-domain.com
```

### Build Fails

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter build apk --release -v

# Check for errors in output
```

### Backend Not Responding

```bash
# Check if running
curl https://your-api-domain.com/api/health

# Check logs
# Railway: Dashboard → Logs
# Heroku: heroku logs --tail
# Docker: docker logs fruit-api
```

### Play Store Review Rejected

```
Common reasons:
1. App crashes on startup
   → Test thoroughly before upload

2. Ads/in-app purchase not disclosed
   → Update store listing if applicable

3. Privacy policy missing
   → Add privacy policy URL

4. Functionality doesn't work
   → Verify API connectivity
   → Check backend is running

5. Spam/Low quality
   → Update screenshots and description
```

---

## 📝 VERSION TRACKING

Keep track of versions deployed:

```
Version 1.0.0 (Initial Release)
- Date: Jan 8, 2026
- Status: Live on Play Store
- Backend: https://your-api.railway.app
- Notes: Initial release

Version 1.0.1 (Bug Fix)
- Date: Jan 15, 2026
- Status: Live on Play Store
- Backend: https://your-api.railway.app
- Notes: Fixed camera permission issue
- Changelog: "Fixed Android camera permissions"
```

---

## ✅ DEPLOYMENT TIMELINE

```
TOTAL TIME: ~4-5 days from start to live

Day 1 (1-2 hours):
├─ Setup backend locally
├─ Setup Flutter locally
└─ Test everything works

Day 1 Evening (30 min):
├─ Build APK/AAB
├─ Upload to Play Store
└─ Submit for review

Day 1 (30 min):
├─ Deploy backend to Railway/Heroku
├─ Update Flutter API URL
└─ Rebuild & test

Days 2-3 (Waiting):
└─ Play Store review process (1-3 days)

Day 3-4 (Real-time):
├─ Monitor: Server logs
├─ Monitor: App crashes (if any)
└─ Monitor: User ratings

Day 4 (if approved):
├─ App live on Play Store ✅
├─ Backend running on cloud ✅
└─ Ready for users! 🎉
```

---

## 🎯 FINAL CHECKLIST BEFORE GOING LIVE

```
Backend:
□ Deployed to cloud (Railway/Heroku/VPS)
□ Health endpoint responding: /api/health
□ API docs available: /docs
□ Environment variables set
□ Logs being captured
□ Error notifications working

Flutter App:
□ Tested with production API URL
□ No hardcoded localhost
□ All permissions working
□ UI looks good on multiple phones
□ Performance acceptable

App Store:
□ Listing complete & approved
□ Screenshots up to date
□ Version number correct
□ Privacy policy linked
□ Support email listed

Monitoring:
□ Error tracking enabled (Sentry/Firebase)
□ Analytics enabled (Firebase Analytics)
□ Backend monitoring active
□ Backup strategy in place

Documentation:
□ README updated
□ Deployment docs created
□ Troubleshooting guide ready
□ Contact info documented
```

---

## 📞 SUPPORT CONTACTS

```
Framework Issues:
- Flutter: https://flutter.dev/docs/
- FastAPI: https://fastapi.tiangolo.com/

Deployment Platforms:
- Railway: https://railway.app/help
- Heroku: https://devcenter.heroku.com/
- Docker: https://docs.docker.com/

App Stores:
- Google Play: https://support.google.com/googleplay
- App Store: https://help.apple.com/app-store-connect/

AI/ML:
- Roboflow: https://docs.roboflow.com/
```

---

**Status**: ✅ Ready for Production  
**Created**: January 8, 2026

---

## 💾 Save This File!

**Print or bookmark this file for quick reference during deployment.**

Deployment jadi lebih mudah dengan checklist ini! ✨
