# API Reference

## Base URL

```
http://127.0.0.1:8000
http://10.0.2.2:8000  (Android emulator)
```

## Authentication

Currently no authentication required (development mode).

---

## Endpoints

### 1. POST /api/detect

Detect fruit quality from image upload.

#### Request

```
POST /api/detect
Content-Type: multipart/form-data

Parameter:
- file (required): Image file (JPEG, PNG, WebP)
  Max size: 5 MB
```

#### Response (200 OK)

```json
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh",
    "confidence": 96.4,
    "recommendation": "Siap dijual"
  },
  "message": null
}
```

#### Response (400 Bad Request)

```json
{
  "detail": "File type 'application/pdf' not allowed. Allowed types: image/jpeg, image/png, image/webp"
}
```

#### HTTP Status Codes

- `200` - Success
- `400` - Invalid file type, file too large, or invalid image
- `413` - Payload too large
- `422` - Missing required field
- `500` - Server error

#### cURL Examples

**Test with image:**

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -F "file=@./sample_banana.jpg"
```

**Test with WebP:**

```bash
curl -X POST "http://127.0.0.1:8000/api/detect" \
  -H "accept: application/json" \
  -F "file=@./image.webp"
```

#### Postman Steps

1. Create new POST request
2. URL: `http://127.0.0.1:8000/api/detect`
3. Go to "Body" tab
4. Select "form-data"
5. Add field: Key = "file", Value = select image file
6. Click "Send"

---

### 2. GET /api/health

Health check endpoint.

#### Request

```
GET /api/health
```

#### Response (200 OK)

```json
{
  "status": "ok",
  "message": "Fruit Quality Detection API is running"
}
```

#### cURL

```bash
curl -X GET "http://127.0.0.1:8000/api/health"
```

---

### 3. GET /

Root endpoint with API information.

#### Request

```
GET /
```

#### Response (200 OK)

```json
{
  "name": "Fruit Quality Detection API",
  "version": "1.0.0",
  "status": "running",
  "docs": "/docs",
  "redoc": "/redoc"
}
```

#### cURL

```bash
curl -X GET "http://127.0.0.1:8000/"
```

---

## Data Models

### PredictionData

```json
{
  "fruit": "Banana|Apple|Orange|Mango|Strawberry",
  "quality": "Fresh|Overripe|Rotten|Defective",
  "confidence": 0.0-100.0,
  "recommendation": "Siap dijual|Perlu penyimpanan khusus|Buang atau olah|Inspeksi lebih lanjut"
}
```

### DetectResponse

```json
{
  "status": "success|error",
  "data": PredictionData | null,
  "message": null | string
}
```

---

## Error Responses

### File Type Not Allowed

```
Status: 400
{
  "detail": "File type 'text/plain' not allowed. Allowed types: image/jpeg, image/png, image/webp"
}
```

### File Too Large

```
Status: 400
{
  "detail": "File size 5242880 bytes exceeds limit (5MB)"
}
```

### Invalid Image

```
Status: 400
{
  "detail": "Invalid image file: cannot identify image file"
}
```

### No File Provided

```
Status: 422
{
  "detail": [
    {
      "type": "missing",
      "loc": ["body", "file"],
      "msg": "Field required"
    }
  ]
}
```

---

## Rate Limiting

Currently no rate limiting (development mode).

---

## CORS Headers

Configured for development. Allowed origins:

- `http://localhost:3000`
- `http://localhost:8080`
- `http://10.0.2.2:8000`
- `http://10.0.2.2:3000`
- `http://127.0.0.1:8000`
- `*` (all origins)

---

## API Documentation

- **Swagger UI**: http://127.0.0.1:8000/docs
- **ReDoc**: http://127.0.0.1:8000/redoc
- **OpenAPI JSON**: http://127.0.0.1:8000/openapi.json

---

## Response Times

Typical response times (dummy inference):

- Health check: < 1ms
- Detect: 10-50ms (file validation) + inference time

---

## File Upload Limits

- **Max file size**: 5 MB
- **Allowed types**: image/jpeg, image/png, image/webp
- **File extensions**: .jpg, .jpeg, .png, .webp

---

## Configuration

All configuration via environment variables in `.env`:

```env
HOST=0.0.0.0
PORT=8000
MAX_UPLOAD_MB=5
ALLOWED_ORIGINS=http://localhost:3000,http://10.0.2.2:8000,*
MODEL_TYPE=dummy
LOG_LEVEL=info
```

---

## Example Integration (Python/requests)

```python
import requests

url = "http://127.0.0.1:8000/api/detect"
with open("fruit_image.jpg", "rb") as f:
    files = {"file": f}
    response = requests.post(url, files=files)

print(response.json())
# Output:
# {
#   "status": "success",
#   "data": {
#     "fruit": "Banana",
#     "quality": "Fresh",
#     "confidence": 96.4,
#     "recommendation": "Siap dijual"
#   },
#   "message": null
# }
```

---

## Example Integration (JavaScript/fetch)

```javascript
const formData = new FormData();
const fileInput = document.getElementById("fileInput");
formData.append("file", fileInput.files[0]);

const response = await fetch("http://127.0.0.1:8000/api/detect", {
  method: "POST",
  body: formData,
});

const data = await response.json();
console.log(data);
```

---

## Example Integration (Flutter/Dart)

```dart
var request = http.MultipartRequest('POST',
    Uri.parse('http://10.0.2.2:8000/api/detect'));
request.files.add(await http.MultipartFile.fromPath('file', imagePath));
var response = await request.send();
var responseData = await response.stream.bytesToString();
var json = jsonDecode(responseData);
print(json);
```

---

**Last Updated**: January 2025  
**API Version**: 1.0.0
