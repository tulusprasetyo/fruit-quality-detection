# Quick Start Guide - Testing Integration

## 🚀 Setup in 5 Minutes

### Step 1: Ensure Backend Running

```bash
# On your backend terminal
cd backend/
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Expected output:

```
Uvicorn running on http://0.0.0.0:8000
```

### Step 2: Launch Flutter App

```bash
cd /flutter/project/roboflow
flutter run
```

Expected: App opens, shows Camera/Detection screen

### Step 3: Test Flow

#### Test 1: Happy Path (Success)

1. Click "Image" button (gallery) or "Camera" (if permissions set)
2. Select/capture a photo
3. Click "Analisis" button
4. ✅ Loading indicator shows
5. ✅ ResultScreen displays: Fruit, Quality, Confidence%, Recommendation
6. ✅ No crash

#### Test 2: Network Error (Disconnect Backend)

1. Stop backend server (Ctrl+C)
2. Pick photo & click "Analisis"
3. ✅ Loading shows
4. ✅ After ~5 sec: Error message appears
5. Message should be: "Tidak dapat terhubung ke server..."
6. ✅ Can try again without crash

#### Test 3: Timeout Error (Slow Backend)

1. Modify backend to add delay:
   ```python
   import time
   @app.post("/api/detect")
   async def detect(file: UploadFile):
       time.sleep(35)  # > 30s timeout in Flutter
   ```
2. Run backend with delay
3. Pick photo & click "Analisis"
4. ✅ Wait for timeout (30s)
5. ✅ Error: "Request timeout. Silakan coba lagi."

#### Test 4: Invalid File

1. Try to send non-image file (if supported by file picker)
2. Backend should return 422
3. ✅ Error: "File format tidak valid..."

---

## 🔍 Debugging

### Check Request Sent to Backend

**Backend logs should show:**

```
POST /api/detect
Content-Type: multipart/form-data
File received: <filename>
```

### Check Response Parsed Correctly

**Add this to see response:**

In `api_detection_service.dart`, after line ~45:

```dart
print('Response status: ${response.statusCode}');
print('Response body: ${response.body}');
```

Then check Flutter logs:

```bash
flutter logs
```

### Check Error Message

**If error occurs, logs will show:**

```
[Error] Gagal menganalisis gambar: <error message>
```

---

## 🔧 Common Issues & Solutions

### Issue 1: "Tidak dapat terhubung ke server"

**Cause**: Backend not running or wrong URL  
**Solution**:

1. Check backend running: `http://localhost:8000` (on your machine)
2. Verify URL in code: `lib/core/constants/app_constants.dart`
3. For Android Emulator: Should be `http://10.0.2.2:8000`
4. For Real Device: Should be `http://<YOUR_IP>:8000`

### Issue 2: "Request timeout"

**Cause**: Backend takes > 30 seconds  
**Solution**:

1. Optimize inference speed on backend
2. Or increase timeout: `lib/core/constants/app_constants.dart`
   ```dart
   static const Duration requestTimeout = Duration(seconds: 60);
   ```

### Issue 3: "File format tidak valid (422)"

**Cause**: Backend expected different file format  
**Solution**:

1. Check backend accepts file field name "file"
2. Check backend accepts jpg/png formats
3. Test with `curl`:
   ```bash
   curl -F "file=@image.jpg" http://localhost:8000/api/detect
   ```

### Issue 4: JSON Parse Error

**Cause**: Response format doesn't match expected  
**Solution**:

1. Check backend response format:
   ```json
   {
     "status": "success",
     "data": {
       "fruit": "Banana",
       "quality": "Fresh",
       "confidence": 96.4,
       "recommendation": "Siap dijual"
     }
   }
   ```
2. Add logging in `api_detection_service.dart`:
   ```dart
   print('JSON Response: ${response.body}');
   ```

### Issue 5: App Crash on ResultScreen

**Cause**: Null values in PredictionResult  
**Solution**:

1. Check model defaults in `prediction_result.dart`
2. Ensure backend returns all required fields

---

## 📊 Testing Matrix

| Scenario     | Input              | Expected                    | Status |
| ------------ | ------------------ | --------------------------- | ------ |
| Happy Path   | Valid image        | Show result screen          | ✅     |
| No Network   | No backend         | Show "Cannot connect" error | ✅     |
| Slow Backend | 35s delay          | Show "Timeout" error        | ✅     |
| Wrong Format | Invalid file       | Show "File format" error    | ✅     |
| Bad JSON     | Malformed response | Show JSON error             | ✅     |

---

## 📝 Backend Test Endpoint

If you want to test just the Flutter side without full inference:

**Simple Mock Endpoint** (add to FastAPI):

```python
@app.post("/api/detect")
async def detect_mock(file: UploadFile = File(...)):
    return {
        "status": "success",
        "data": {
            "fruit": "Banana",
            "quality": "Fresh",
            "confidence": 96.4,
            "recommendation": "Siap dijual"
        }
    }
```

---

## 🎬 Demo Flow

**Total time: ~2 minutes**

1. **Start (30 sec)**

   - Run backend
   - Run Flutter app

2. **Test 1 - Success (30 sec)**

   - Pick image
   - See loading
   - See result

3. **Test 2 - Error (30 sec)**

   - Stop backend
   - Pick image
   - See error message

4. **Validate (30 sec)**
   - Check logs
   - Verify no crashes
   - Take screenshots

---

## ✅ Sign-Off Checklist

- [ ] Backend running on http://10.0.2.2:8000
- [ ] Flutter app compiles: `flutter run`
- [ ] Can pick photo from gallery
- [ ] Click "Analisis" shows loading
- [ ] Backend receives POST request
- [ ] Flutter shows result (fruit, quality, confidence)
- [ ] Disconnect backend → error message (no crash)
- [ ] All UI elements visible
- [ ] No console errors (except expected logs)

---

## 📞 Support

If issues occur:

1. **Check logs**:

   ```bash
   flutter logs
   ```

2. **Verify backend URL**:

   - Edit `lib/core/constants/app_constants.dart`
   - Change `apiBaseUrl` to correct IP

3. **Review error message**:

   - Open SnackBar/Dialog carefully
   - Use `_formatErrorMessage()` for context

4. **Test with curl**:
   ```bash
   curl -F "file=@test.jpg" http://10.0.2.2:8000/api/detect
   ```

---

**Ready to test?** Let's go! 🚀
