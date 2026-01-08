# ✅ PRODUCTION TESTING CHECKLIST

**Comprehensive testing untuk memastikan production readiness.**

---

## 📋 Phase 1: Pre-Deployment Testing

### Backend (Local Testing)

```
□ Backend running locally: uvicorn app.main:app --reload --port 8000
□ Roboflow API key is valid and accessible
□ Test detection endpoint:
  curl -X POST http://localhost:8000/api/detect \
    -F "file=@test_fruit.jpg"
□ Response format correct (JSON with fruit, quality, confidence)
□ Response time < 30 seconds
□ No error logs in console
□ Health endpoint: http://localhost:8000/api/health returns 200
□ Swagger UI: http://localhost:8000/docs loads successfully
```

### Flutter (Local Testing)

```
□ flutter analyze shows 0 errors
□ flutter test all tests PASS
□ No console warnings
□ No hardcoded credentials in code
□ apiBaseUrl correctly set to: http://10.0.2.2:8000 (for emulator)
□ Can build debug APK: flutter build apk
□ Can run app: flutter run
```

---

## 🌐 Phase 2: Production Deployment Verification

### Render Deployment

```
□ Account created on Render.com
□ Repository connected to Render
□ Docker build successful (logs show "Build succeeded")
□ Service deployed and running
□ Service URL obtained: https://fruit-quality-api.onrender.com
□ Health check passing (Render dashboard shows green)
```

### Render Environment Variables

```
□ ROBOFLOW_API_KEY set and valid
□ ROBOFLOW_WORKSPACE = tulus-prasetyo-9nvot
□ USE_ROBOFLOW_WORKFLOW = true
□ MODEL_TYPE = roboflow
□ HTTP_READ_TIMEOUT = 60.0 (or higher)
□ All critical variables set (no missing ones)
```

### Backend Production Testing

```
Test API Endpoints:
□ https://fruit-quality-api.onrender.com/api/health → 200 OK
□ https://fruit-quality-api.onrender.com/docs → Swagger UI loads
□ https://fruit-quality-api.onrender.com/redoc → ReDoc loads

Test Detection:
□ POST /api/detect accepts image file
□ Response includes: fruit, quality, confidence, recommendation
□ Confidence is 0-100 range
□ No timeout (< 60 seconds)
□ Response time is acceptable (typically 5-30s)

Check Logs in Render:
□ No ERROR level logs
□ No repeated error patterns
□ Health check logs show periodic requests
□ Inference requests logged successfully
```

---

## 📱 Phase 3: Flutter Configuration Update

### Code Update

```
□ File: lib/core/constants/app_constants.dart
□ OLD: static const String apiBaseUrl = 'http://10.0.2.2:8000';
□ NEW: static const String apiBaseUrl = 'https://fruit-quality-api.onrender.com';
□ Verify: grep "apiBaseUrl" shows correct URL
□ No other localhost or 10.0.2.2 references remain
□ No hardcoded IP addresses anywhere in code
```

### Build Preparation

```
□ flutter clean completed
□ flutter pub get successful
□ flutter analyze shows 0 errors
□ flutter test all tests PASS
□ No pending changes in lib/
□ Enough disk space (5+ GB)
```

---

## 🔨 Phase 4: Build APK & AAB

### APK Build

```
Command: flutter build apk --release

Verify:
□ Build completes without errors
□ File exists: build/app/outputs/flutter-apk/app-release.apk
□ File size: 45-55 MB (normal range)
□ File is not corrupted (can list contents)
□ Hash different from previous builds (fresh build)
```

### AAB Build

```
Command: flutter build appbundle --release

Verify:
□ Build completes without errors
□ File exists: build/app/outputs/bundle/release/app-release.aab
□ File size: 30-40 MB (smaller than APK)
□ File is not corrupted
□ Contains all required configurations
```

---

## 🧪 Phase 5: Emulator Testing

### Android Emulator (Development Testing)

```
Setup:
□ Android emulator running (API 28+)
□ Emulator has adequate resources (2+ GB RAM)
□ Network access from emulator

Install App:
□ flutter run -d emulator-5554 succeeds
□ App launches without crash
□ No native code exceptions

Functionality:
□ Camera screen loads
□ Gallery button works
□ Can take a picture
□ Photo preview displays
□ "Analisis" button clickable

Backend Connection:
□ Clicking "Analisis" shows loading spinner
□ No "connection refused" errors
□ No immediate timeout
□ Loading spinner animates (not frozen)

Result Display:
□ After 5-15 seconds, result screen appears
□ Displays correct fruit name
□ Shows quality (Fresh/Rotten)
□ Displays confidence percentage
□ Recommendation text visible

Error Handling:
□ Close app and restart (no crash)
□ Analyze same image twice (works)
□ Try with large image (handles gracefully)
□ Try with non-fruit image (returns result)
```

---

## 📱 Phase 6: Real Device Testing

### Pre-Testing Setup

```
Device Requirements:
□ Physical Android device (Android 8+)
□ Connected via USB with debugging enabled
□ Sufficient storage (500+ MB free)
□ Network connectivity enabled (WiFi or mobile data)
□ Battery level > 50%

Verification:
□ adb devices shows device connected
□ Device screen unlocked
□ No pending system updates
```

### Installation

```
□ Build APK created: build/app/outputs/flutter-apk/app-release.apk
□ APK file copied to device OR
□ APK installed via: adb install -r build/app/outputs/flutter-apk/app-release.apk
□ Installation successful (no errors)
□ App appears in home screen
□ App is launchable
```

### Permissions Testing

```
App Launch:
□ App starts without crash
□ Permission dialog for camera appears
□ User can grant camera permission
□ Permission dialog for storage appears
□ User can grant storage permission
□ App continues without restart needed
```

### Feature Testing

```
Home/Dashboard Screen:
□ UI renders correctly
□ No layout overflow
□ Buttons are clickable
□ Navigation works

Camera Screen:
□ Camera preview displays
□ Camera preview is responsive
□ Gallery button accessible
□ Take photo button works
□ Flash button functional (if available)
□ Photo captured and displayed

Image Selection:
□ Gallery picker launches
□ Can select image from gallery
□ Selected image displays in preview
□ Image quality acceptable

Analysis (Critical Test):

□ BEFORE clicking "Analisis":
  - Image is selected
  - Internet is working
  - Backend is responding

□ WHILE analyzing:
  - Loading spinner appears
  - Spinner animates smoothly
  - UI is not frozen
  - Can't click analyze again while loading
  - Status text shows "Analyzing..." or similar

□ AFTER analysis (5-30 seconds):
  - Result screen appears
  - Result data displays:
    ☐ Fruit name (match with actual fruit in image)
    ☐ Quality status (Fresh or Rotten)
    ☐ Confidence % (0-100)
    ☐ Recommendation text (readable)
  - No error messages
  - No server errors (5xx)
  - No timeout errors

Result Screen:
□ Data displays in readable format
□ Share button functional
□ History button leads to history
□ Back button returns to camera screen
□ No duplicate results

Multiple Analysis:
□ Can go back to camera screen
□ Can select another image
□ Can analyze again
□ No accumulation of errors
□ No memory leaks (app doesn't slow down)

Network Switching:
□ Analyze on WiFi - works
□ Analyze on mobile data - works
□ Switch between networks during analysis - handles gracefully
```

### Error Handling Testing

```
Timeout Scenarios:
□ If backend doesn't respond within 90 seconds
□ User sees meaningful error message
□ Error message is in Indonesian
□ User can retry analysis
□ App doesn't crash

Server Error (5xx):
□ If backend returns 500
□ User sees error message
□ Message suggests contacting support
□ User can retry

No Network:
□ Turn off WiFi and mobile data
□ Try to analyze
□ App shows "No internet" or similar
□ Not a crash, but handled gracefully

Invalid Image:
□ Select text file or invalid image
□ Backend may return error
□ App handles response gracefully
□ No crash

Large Image:
□ Select very large image (10+ MB)
□ App compresses before sending
□ No crash or freeze
□ Completes successfully
```

### Performance Testing

```
Loading Time:
□ App launches within 3 seconds
□ Camera preview appears within 2 seconds
□ Clicking analyze initiates immediately

Analysis Time:
□ First analysis: 10-30 seconds typical
□ Subsequent analyses: 5-30 seconds
□ No analysis hangs indefinitely

Memory Usage:
□ App doesn't slow down after 5+ analyses
□ No visible memory leaks
□ App stays responsive

Battery:
□ Analyze doesn't drain battery unusually fast
□ Camera use reasonable
□ Network use reasonable for inference
```

### UI/UX Testing

```
Appearance:
□ Text is readable (font size appropriate)
□ Colors match design (dark/light theme)
□ Layout adapts to screen size
□ No overlapping elements
□ Images display correctly

Responsiveness:
□ Buttons are clickable
□ Gestures work (swipe, back, etc)
□ Transitions smooth
□ No obvious UI lag

Localization:
□ All text in Indonesian
□ Date/time formatted correctly
□ Number format correct (. vs ,)
```

---

## 🔗 Phase 7: Integration Testing

### End-to-End Flow

```
1. App Launch
   □ App starts cleanly
   □ No splash screen errors
   □ Home screen displays

2. Navigate to Camera
   □ Click camera button/tab
   □ Camera screen loads
   □ Preview starts

3. Capture Image
   □ Take photo or select from gallery
   □ Image displays in preview
   □ Image is selectable multiple times

4. Send to Backend
   □ Click "Analisis"
   □ Multipart request sent
   □ Backend receives image
   □ Roboflow API called

5. Get Result
   □ Backend processes image
   □ Result returned with fruit, quality, confidence
   □ Flutter displays in result screen

6. Verify Accuracy
   □ Fruit name matches actual fruit in image
   □ Quality assessment seems reasonable
   □ Confidence score is realistic (not always 99%)
   □ Recommendation is helpful
```

### Backend Response Validation

```
Response Format:
□ Valid JSON
□ Contains "status": "success"
□ Contains "data" object
□ Data has: fruit, quality, confidence, recommendation

Data Validation:
□ fruit: non-empty string (fruit name)
□ quality: "Fresh" or "Rotten" (or similar valid status)
□ confidence: number 0-100
□ recommendation: non-empty string

Edge Cases:
□ Unknown fruit → returns valid response with "Unknown"
□ Blurry image → returns response (quality may be different)
□ Non-fruit object → returns response (may say "Not a fruit")
□ Empty response → handled gracefully (shows error)
```

---

## 📊 Phase 8: Production Readiness Verification

### Code Quality

```
□ flutter analyze: 0 errors, 0 warnings (or only non-blocking)
□ flutter test: all tests pass
□ No console output in release build
□ No debug prints remain
□ No TODO comments for critical features
```

### Security

```
□ No API keys in code (uses environment variables)
□ HTTPS used for backend communication
□ No personal data logged
□ Permission requests justified
□ No security warnings from flutter
```

### Performance

```
□ App builds successfully
□ APK size reasonable (45-55 MB)
□ AAB size reasonable (30-40 MB)
□ Startup time < 3 seconds
□ Response time < 60 seconds for analysis
```

### Accessibility

```
□ Text is readable (good contrast)
□ Touch targets are large enough (48+ DP)
□ Images have alt text or description
□ Can navigate with keyboard (where applicable)
```

---

## 🎯 Phase 9: Final Sign-Off

### Before Going Live

```
Backend Stability:
□ Render service running > 24 hours without restart
□ No error spikes in logs
□ All health checks passing
□ Response times consistent

Flutter Quality:
□ All tests pass on real device
□ No crash reports
□ No permission issues
□ All features working as designed

User Experience:
□ Entire flow tested end-to-end
□ Error messages are helpful
□ Loading states are clear
□ No confusing UX patterns

Documentation:
□ README updated with Render URL
□ Troubleshooting guide prepared
□ User guide prepared
□ Known issues documented
```

### Deployment Ready

```
Backend:
✅ Deployed to Render
✅ HTTPS certificate valid
✅ All env vars set
✅ Health check passing
✅ Logs clean
✅ Performance acceptable

Frontend:
✅ Updated to production URL
✅ Build successful (APK & AAB)
✅ Tested on real device
✅ All features working
✅ No hardcoded values

Integration:
✅ End-to-end tested
✅ Backend and frontend communicating
✅ Error handling complete
✅ Performance metrics good

Documentation:
✅ Deployment notes
✅ Troubleshooting guide
✅ User documentation
✅ API documentation
```

---

## 📝 Test Results Log

```
Date: _______________
Tester: _______________

Backend Testing:
□ Health endpoint: PASS / FAIL
□ Swagger UI: PASS / FAIL
□ Inference: PASS / FAIL
  Response time: ___ seconds
  Confidence: ____%

Frontend Testing:
□ Build: PASS / FAIL
□ Install: PASS / FAIL
□ Launch: PASS / FAIL

Device Testing:
□ Device: _______________
□ Camera: PASS / FAIL
□ Gallery: PASS / FAIL
□ Analysis: PASS / FAIL
  Response time: ___ seconds

Results:
□ Fruit: _________________
□ Quality: ________________
□ Confidence: ____%
□ Recommendation: _________

Issues Found:
1. ___________________________________
2. ___________________________________
3. ___________________________________

Sign-Off:
Tested By: _________________
Date: _________________
Status: READY / NOT READY
```

---

## 🚨 Critical Issues (Must Fix Before Deployment)

```
❌ CRITICAL (Stop Deployment):
  □ App crashes on launch
  □ Backend API not responding
  □ Connection refused errors
  □ Roboflow API not working
  □ Build fails
  □ Security issues

⚠️ HIGH (Must Fix):
  □ Analysis always times out
  □ Results showing incorrect data
  □ Permissions not granted
  □ UI not displaying correctly
  □ Error messages not helpful

📌 MEDIUM (Nice to Fix):
  □ Animation stuttering
  □ Slow response times
  □ Minor UI alignment issues

💡 LOW (Document):
  □ Feature requests
  □ UI improvements
  □ Performance optimization ideas
```

---

**Status**: TESTING READY ✅

Use this checklist to verify production readiness before final launch.

Last Updated: January 8, 2026
