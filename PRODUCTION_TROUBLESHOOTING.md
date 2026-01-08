# 🆘 PRODUCTION TROUBLESHOOTING GUIDE

**Common issues dan solusinya untuk production deployment.**

---

## 🔴 CRITICAL ISSUES

### Issue 1: Backend Won't Deploy to Render

#### Symptoms

```
❌ Build fails in Render dashboard
❌ Error logs show build errors
❌ Service won't start
```

#### Solutions

**1. Check Docker Build Errors**

```
Action: Look at Render build logs
Location: Dashboard → Your Service → Logs
```

Common errors:

```
ERROR: requirements.txt not found
→ Solution: Dockerfile should be in backend/ folder
           Render should detect Dockerfile automatically

ERROR: pip install failed
→ Solution: Check internet connectivity
           Check requirements.txt is valid
           Try: pip install -r requirements.txt locally

ERROR: Permission denied
→ Solution: Ensure Dockerfile has correct permissions
           Check file ownership
```

**2. Fix requirements.txt**

```bash
# Test locally first
cd backend
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
# If this works, requirements.txt is fine

# If fails, identify problem package
pip install <package-name>==<version>

# Once fixed, commit and push
git add requirements.txt
git commit -m "Fix requirements.txt"
git push origin main
# Render will rebuild automatically
```

**3. Check Python Version**

```dockerfile
# Ensure Dockerfile uses supported Python version
FROM python:3.10-slim  # This is fine
# NOT: FROM python:2.7  (too old)
# NOT: FROM python:3.13  (maybe not supported)
```

#### Prevention

- ✅ Test Docker build locally: `docker build -t test .`
- ✅ Test requirements.txt: `pip install -r requirements.txt`
- ✅ Use pinned versions in requirements.txt

---

### Issue 2: Backend Crashes Immediately After Deploying

#### Symptoms

```
❌ Service starts then immediately crashes
❌ Health check fails
❌ Logs show startup errors
```

#### Solutions

**1. Check Environment Variables**

In Render dashboard:

```
Service → Settings → Environment Variables
```

Verify these are set:

```
☐ ROBOFLOW_API_KEY = (your actual key)
☐ ROBOFLOW_WORKSPACE = tulus-prasetyo-9nvot
☐ USE_ROBOFLOW_WORKFLOW = true
☐ MODEL_TYPE = roboflow
```

**If missing:**

```
1. Add them in Render dashboard
2. Trigger redeploy (manual deploy)
3. Wait for restart
4. Check logs again
```

**2. Check API Key Validity**

```bash
# Test your Roboflow API key
curl -X POST "https://detect.roboflow.com/workflows/tulus-prasetyo-9nvot/Detect%20and%20Classify" \
  -H "Content-Type: image/jpeg" \
  -d @test-image.jpg \
  -G --data-urlencode api_key=YOUR_API_KEY

# If 401: API key invalid
# If 404: Workspace/workflow not found
# If 200: API key is valid
```

**3. Check Logs for Specific Error**

In Render:

```
1. Go to Logs tab
2. Look for ERROR or CRITICAL messages
3. Common errors:

"No module named 'fastapi'"
→ requirements.txt not installed
→ Rebuild Docker image (manual deploy)

"ROBOFLOW_API_KEY not set"
→ Environment variable not configured
→ Add in Render dashboard

"Connection timeout to Roboflow"
→ Network issue
→ Check Roboflow API status
→ Try manual test with curl

"Port already in use"
→ Unlikely, but Render should handle this
→ Check if 8000 is hardcoded elsewhere
```

#### Prevention

- ✅ Test locally first: `uvicorn app.main:app --reload`
- ✅ Verify all env vars before deploying
- ✅ Keep Render logs open during first deployment

---

### Issue 3: Flutter App Can't Connect to Backend

#### Symptoms

```
❌ App shows "Connection refused" error
❌ App shows "Unable to connect" message
❌ Stuck on loading spinner
```

#### Solutions

**1. Verify Backend is Running**

```bash
# Test backend URL
curl https://fruit-quality-api.onrender.com/api/health

# Expected response:
# {"status":"ok"}

# If fails:
# - Check if Render service is running
# - Check if URL is correct
# - Check Render logs
```

**2. Check Flutter Configuration**

File: `lib/core/constants/app_constants.dart`

```dart
// Should be:
static const String apiBaseUrl = 'https://fruit-quality-api.onrender.com';

// NOT:
// 'http://fruit-quality-api.onrender.com'  (missing https)
// 'http://10.0.2.2:8000'  (old development URL)
// 'http://localhost:8000'  (won't work on device)
```

**3. Verify Build Includes New URL**

```bash
# Rebuild after changing URL
flutter clean
flutter build apk --release

# Or for testing:
flutter run

# Check logs show new URL:
flutter logs | grep -i "api\|http"
```

**4. Test Network Connection**

On the device:

```
1. Check WiFi/Mobile is on
2. Open browser on device
3. Try: https://fruit-quality-api.onrender.com/docs
4. Should load Swagger UI
5. If doesn't load: network issue or DNS
```

**5. Check Firewall/Network**

```bash
# If corporate/restricted network
- Try different network (personal WiFi)
- Try different device

# On VPN
- Some VPNs block external API calls
- Try without VPN

# Behind firewall
- Firewall may block https://fruit-quality-api.onrender.com
- Contact IT to whitelist Render domain
```

#### Prevention

- ✅ Verify URL before building release APK
- ✅ Test on real device (not just emulator)
- ✅ Check network connectivity separately

---

## 🟡 MAJOR ISSUES

### Issue 4: Backend Timeout (Inference Takes Too Long)

#### Symptoms

```
⏰ Analysis loading spinner stays for > 90 seconds
⏰ Then shows "timeout" error
⏰ Logs show no response from backend
```

#### Solutions

**1. Check Roboflow API Status**

```bash
# Test Roboflow API directly
time curl -X POST "https://detect.roboflow.com/workflows/tulus-prasetyo-9nvot/Detect%20and%20Classify" \
  -H "Content-Type: image/jpeg" \
  -d @large-fruit-image.jpg \
  -G --data-urlencode api_key=YOUR_API_KEY

# Note the response time
# - < 5s: Normal
# - 5-30s: Acceptable (busy)
# - > 30s: Slow (check Roboflow status)
# - > 60s: Timeout (Roboflow overloaded or API key issue)
```

**2. Increase Timeout in Flask**

File: `lib/core/constants/app_constants.dart`

Current:

```dart
static const Duration requestTimeout = Duration(seconds: 90);
```

If timeout happening at exactly 90s:

```dart
// Increase to 120s
static const Duration requestTimeout = Duration(seconds: 120);
```

Also in backend: `backend/app/config.py`

```python
HTTP_READ_TIMEOUT: float = float(os.getenv("HTTP_READ_TIMEOUT", "60.0"))

# Increase to:
HTTP_READ_TIMEOUT: float = float(os.getenv("HTTP_READ_TIMEOUT", "90.0"))
```

Set in Render:

```
Environment Variable: HTTP_READ_TIMEOUT = 90.0
```

**3. Optimize Image Size**

File: `lib/core/constants/app_constants.dart`

Current:

```dart
static const int imageMaxWidth = 1024;
static const int imageMaxHeight = 1024;
static const int imageQuality = 70;
```

Reduce to speed up:

```dart
static const int imageMaxWidth = 512;  // Was 1024
static const int imageMaxHeight = 512;  // Was 1024
static const int imageQuality = 50;     // Was 70 (reduces file size)
```

**4. Check Roboflow Plan**

```
Roboflow Free Plan:
- Limited API calls per month
- May have rate limiting
- If hitting limit: upgrade plan or wait for reset

Solution:
- Check Roboflow dashboard for usage
- Upgrade plan if needed
- Or reduce number of test calls
```

**5. Check Network Speed**

On device:

```
1. Open SpeedTest app
2. Check upload speed
3. Slow upload → image takes longer to send
4. Slow download → response takes longer to receive

If < 1 Mbps:
- Use better network (faster WiFi, mobile data)
```

#### Prevention

- ✅ Test locally first (measure inference time)
- ✅ Optimize image size before sending
- ✅ Set reasonable timeouts (60-90 seconds)
- ✅ Monitor Roboflow usage quota

---

### Issue 5: Backend Returns Wrong Results

#### Symptoms

```
❌ Fruit detection is wrong (says apple when banana)
❌ Quality always shows "Fresh" even for rotten
❌ Confidence score unrealistic (always 99%)
```

#### Solutions

**1. Verify Roboflow Model**

Check if your Roboflow model is trained correctly:

```
1. Login to Roboflow dashboard
2. Go to Workspace
3. Check model version and deployment
4. Verify model was trained on your fruit dataset
5. Check model accuracy metrics
```

**2. Test with Roboflow Directly**

```bash
# Upload test image directly to Roboflow
curl -X POST "https://detect.roboflow.com/workflows/{workspace}/{workflow}" \
  -H "Content-Type: image/jpeg" \
  -d @test-image.jpg \
  -G --data-urlencode api_key=YOUR_API_KEY

# If Roboflow returns wrong result:
# - Problem is with Roboflow model
# - Retrain model with better data
# - Not an issue with Flutter/backend code
```

**3. Check Image Quality**

```
If model was trained on good quality images:
- But you're testing with bad quality
- Results will be poor

Solutions:
- Ensure good lighting when taking photos
- Ensure fruit is visible in frame
- Ensure image is in focus
- Avoid shadows
```

**4. Verify Confidence Threshold**

If confidence is always 99%, check backend processing:

File: `backend/app/services/model_service.py`

```python
# Check if confidence is being scaled correctly
# Roboflow returns 0-1
# We should scale to 0-100

confidence_percent = confidence * 100
```

#### Prevention

- ✅ Test Roboflow model separately
- ✅ Use quality images for testing
- ✅ Monitor first production results

---

## 🟠 MODERATE ISSUES

### Issue 6: App Crashes on Launch

#### Symptoms

```
❌ App starts then immediately crashes
❌ No error message, just closes
❌ Or shows white screen
```

#### Solutions

**1. Check Flutter Logs**

```bash
# If app running via flutter run:
flutter logs

# Or install APK and check logs:
adb logcat | grep -i "error\|exception"

# Look for specific error:
# - MissingPluginException: No implementation found
# - ClassNotFoundException
# - NullPointerException
```

**2. Most Common Cause: Missing URL**

If you see "SocketException" or network errors:

File: `lib/core/constants/app_constants.dart`

```dart
// Check this is NOT empty or null
static const String apiBaseUrl = 'https://fruit-quality-api.onrender.com';
```

**3. Permission Issues**

```
If you see "PermissionDeniedException":

Add to Android Manifest: android/app/src/main/AndroidManifest.xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />

Already should be there, but verify.
```

**4. Clean Build**

```bash
flutter clean
rm -rf build/
flutter pub get
flutter run

# Or rebuild APK:
flutter build apk --release
```

#### Prevention

- ✅ Test on emulator first
- ✅ Check logs immediately
- ✅ Verify all dependencies installed

---

### Issue 7: Very Slow App Performance

#### Symptoms

```
⏸️ App is laggy and sluggish
⏸️ Takes 10+ seconds to navigate
⏸️ Memory usage keeps increasing
```

#### Solutions

**1. Check Memory Usage**

```bash
# Via Android Studio:
1. Run app on device
2. Open Logcat
3. Monitor memory usage
4. Check for memory leaks

# Or via command:
adb shell dumpsys meminfo com.example.roboflow | head -20
```

**2. Profile App**

```bash
# Use Flutter DevTools
flutter pub global activate devtools
flutter devtools

# Then in another terminal:
flutter run --profile

# Opens DevTools where you can:
- See memory usage
- See frame rates
- Identify slow widgets
- See CPU usage
```

**3. Reduce Build Size**

APK too large can cause slow load:

```bash
# Build with splits (smaller APKs per architecture)
flutter build apk --release --split-per-abi

# Generates:
# - app-arm64-v8a-release.apk (~30 MB)
# - app-armeabi-v7a-release.apk (~28 MB)
```

**4. Optimize Images**

Files: `assets/images/*`

```
- Compress images offline before adding to assets
- Use webp format instead of PNG
- Limit asset file sizes

Check: pubspec.yaml
  assets:
    - assets/images/

If many large images → adds to APK size → slower load
```

#### Prevention

- ✅ Test on lower-end device
- ✅ Monitor memory during development
- ✅ Use profiling tools during development

---

## 🔵 MINOR ISSUES

### Issue 8: Permission Not Granted

#### Symptoms

```
📷 Camera button doesn't work
📷 Gallery picker doesn't work
📷 App requests permission but doesn't continue
```

#### Solutions

**1. Android Permissions**

File: `android/app/src/main/AndroidManifest.xml`

Should have:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

**2. Runtime Permission Request**

Flutter should auto-request (using permission_handler package).

If not working:

```bash
# Check if permission_handler is in pubspec.yaml
grep permission_handler pubspec.yaml

# If not, add:
flutter pub add permission_handler
```

**3. Check Device Settings**

On Android device:

```
1. Settings → Apps → Your App
2. Permissions → Camera (should be Allowed)
3. Permissions → Storage (should be Allowed)

If Denied:
1. Click permission
2. Select "Allow"
3. Restart app
```

**4. Test on Fresh Install**

```bash
# Uninstall and reinstall
adb uninstall com.example.roboflow
flutter run

# Should show permission dialog again
# User should grant
```

#### Prevention

- ✅ Request permissions on app launch
- ✅ Handle permission denial gracefully
- ✅ Explain why permissions needed

---

### Issue 9: UI Text Overlapping or Broken Layout

#### Symptoms

```
🎨 Text is cut off
🎨 Buttons overlap
🎨 Layout looks different on different devices
```

#### Solutions

**1. Check Screen Sizes**

Test on multiple device sizes:

```bash
# Emulator different sizes
flutter emulators --launch small-phone  # 4-5"
flutter emulators --launch medium-phone  # 5-6"
flutter emulators --launch large-tablet   # 10"+

flutter run -d <emulator-id>
```

**2. Responsive Layout**

Check that UI uses responsive sizing:

File: `lib/features/detection/screens/*.dart`

Should use:

```dart
// Responsive instead of fixed pixels
var width = MediaQuery.of(context).size.width;
var height = MediaQuery.of(context).size.height;

// For text:
Text('...', style: Theme.of(context).textTheme.headlineSmall)

// NOT:
Text('...', style: TextStyle(fontSize: 24))  // Fixed, bad for small screens
```

**3. Check Constrains**

Widget might have width constraint too tight:

```dart
// Bad:
SizedBox(width: 200, child: Text('Very long text'))

// Good:
Expanded(child: Text('Very long text', overflow: TextOverflow.ellipsis))
```

#### Prevention

- ✅ Test on multiple device sizes
- ✅ Use responsive widgets (Expanded, Flexible, MediaQuery)
- ✅ Enable text overflow handling

---

## 📋 Quick Reference: Common Errors & Fixes

| Error                       | Cause                      | Fix                              |
| --------------------------- | -------------------------- | -------------------------------- |
| `Connection refused`        | Backend not running        | Start Render service             |
| `timeout`                   | Inference too slow         | Increase timeout, optimize image |
| `401 Unauthorized`          | Bad API key                | Verify ROBOFLOW_API_KEY          |
| `404 Not Found`             | Wrong endpoint             | Check URL in code                |
| `500 Internal Server Error` | Backend crash              | Check logs, restart service      |
| `permission denied`         | App not granted permission | Grant in device settings         |
| `MissingPluginException`    | Plugin not installed       | `flutter pub get`                |
| `ClassNotFoundException`    | Android code issue         | Clean build                      |
| `null pointer`              | Null safety issue          | Debug and fix                    |
| `out of memory`             | App using too much RAM     | Optimize, rebuild APK            |
| `build failed`              | Gradle/build issue         | `flutter clean`, rebuild         |

---

## 🆘 When All Else Fails

### Debug Checklist

```
1. Restart everything:
   - Stop app
   - Disconnect device
   - Close emulator
   - Kill backend service
   - Restart

2. Clean build:
   flutter clean
   flutter pub get
   flutter build apk --release

3. Check basics:
   - Internet working?
   - Backend running?
   - URL correct?
   - API key valid?

4. Test in isolation:
   - Test backend with curl
   - Test flutter in emulator
   - Test on different device

5. Review logs:
   - flutter logs
   - adb logcat
   - Render dashboard logs
```

### Get Help

```
1. Check existing issues/docs
2. Read error message carefully
3. Search online for exact error
4. Test with minimal example
5. Contact team with:
   - Exact error message
   - Steps to reproduce
   - Logs
   - Screenshots
   - Device info
```

---

**Status**: TROUBLESHOOTING READY ✅

This guide covers 90% of common issues. For other issues, debug using the methodology above.

Last Updated: January 8, 2026
