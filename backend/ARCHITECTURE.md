# 🏗️ Architecture Diagram - Roboflow Workflow Integration

---

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         FLUTTER APP                             │
│                    (Fruit Detection UI)                         │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ • Camera upload                                          │  │
│  │ • Display results (Fresh/Rotten/Overripe/Unknown)      │  │
│  │ • Show confidence & recommendation                      │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────┬──────────────────────────────────────────────┘
                  │
                  │ POST /api/detect
                  │ multipart/form-data {file: image}
                  │
                  ▼
┌─────────────────────────────────────────────────────────────────┐
│                    FASTAPI BACKEND                              │
│              (Fruit Quality Detection API)                      │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  main.py                                               │   │
│  │  • CORS for Flutter                                    │   │
│  │  • Route: POST /api/detect                             │   │
│  └────────────────────────────────────────────────────────┘   │
│                          │                                      │
│                          ▼                                      │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  detect.py (API Endpoint)                              │   │
│  │  • File validation                                     │   │
│  │  • Call ModelService.predict_image()                  │   │
│  │  • Return DetectResponse                               │   │
│  └────────────────────────────────────────────────────────┘   │
│                          │                                      │
│                          ▼                                      │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  ModelService (model_service.py)                       │   │
│  │                                                        │   │
│  │  ┌──────────────────────────────────────────────────┐ │   │
│  │  │ predict_image(file)                              │ │   │
│  │  │  1. Check USE_ROBOFLOW_WORKFLOW flag             │ │   │
│  │  │  2. Call _roboflow_workflow_inference()          │ │   │
│  │  └──────────────────────────────────────────────────┘ │   │
│  │                      │                                  │   │
│  │                      ▼                                  │   │
│  │  ┌──────────────────────────────────────────────────┐ │   │
│  │  │ _roboflow_workflow_inference()                   │ │   │
│  │  │  1. Validate API key                             │ │   │
│  │  │  2. Read image bytes                             │ │   │
│  │  │  3. Call Roboflow API (httpx async)              │ │   │
│  │  │  4. Check response status                        │ │   │
│  │  │  5. Parse JSON response                          │ │   │
│  │  │  6. Call _parse_workflow_response()              │ │   │
│  │  └──────────────────────────────────────────────────┘ │   │
│  │                      │                                  │   │
│  │                      ▼                                  │   │
│  │  ┌──────────────────────────────────────────────────┐ │   │
│  │  │ _parse_workflow_response()                       │ │   │
│  │  │  1. Extract predictions array                    │ │   │
│  │  │  2. Handle empty predictions                     │ │   │
│  │  │  3. Get highest confidence prediction            │ │   │
│  │  │  4. Extract class label & confidence             │ │   │
│  │  │  5. Call _map_quality()                          │ │   │
│  │  │  6. Return PredictionData                        │ │   │
│  │  └──────────────────────────────────────────────────┘ │   │
│  │                      │                                  │   │
│  │                      ▼                                  │   │
│  │  ┌──────────────────────────────────────────────────┐ │   │
│  │  │ _map_quality()                                   │ │   │
│  │  │  1. Parse class label (case-insensitive)         │ │   │
│  │  │  2. Match patterns:                              │ │   │
│  │  │     • fresh/good → "Fresh" ✅                    │ │   │
│  │  │     • overripe/matang → "Overripe" 🟡            │ │   │
│  │  │     • rotten/bad → "Rotten" ❌                   │ │   │
│  │  │     • other → "Unknown" ❓                       │ │   │
│  │  │  3. Generate recommendation                      │ │   │
│  │  │  4. Check confidence (flag if < 60%)             │ │   │
│  │  │  5. Return (quality, recommendation)             │ │   │
│  │  └──────────────────────────────────────────────────┘ │   │
│  │                      │                                  │   │
│  │                      ▼                                  │   │
│  │  ┌──────────────────────────────────────────────────┐ │   │
│  │  │ PredictionData                                   │ │   │
│  │  │ {                                                │ │   │
│  │  │   fruit: "Banana",                               │ │   │
│  │  │   quality: str,                                  │ │   │
│  │  │   confidence: float (0-100),                     │ │   │
│  │  │   recommendation: str                            │ │   │
│  │  │ }                                                │ │   │
│  │  └──────────────────────────────────────────────────┘ │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐   │
│  │  config.py (Settings)                                  │   │
│  │  • ROBOFLOW_API_KEY                                    │   │
│  │  • ROBOFLOW_WORKSPACE                                 │   │
│  │  • ROBOFLOW_WORKFLOW_NAME                             │   │
│  │  • USE_ROBOFLOW_WORKFLOW                              │   │
│  │  • All from .env file                                 │   │
│  └────────────────────────────────────────────────────────┘   │
└─────────────────┬──────────────────────────────────────────────┘
                  │
                  │ Response: JSON {status, data, message}
                  │
                  ▼
┌─────────────────────────────────────────────────────────────────┐
│                         FLUTTER APP                             │
│                                                                 │
│  • Display quality badge (Fresh/Rotten/Overripe/Unknown)       │
│  • Show confidence percentage                                  │
│  • Display recommendation message                              │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Flow - Detailed

### 1. Image Upload

```
Flutter App
    │
    ├─ Capture image from camera
    ├─ POST to /api/detect
    └─ body: multipart/form-data {file: image_bytes}
         │
         ▼
    FastAPI Receives Request
```

### 2. Validation

```
FastAPI /api/detect
    │
    ├─ Check file exists
    ├─ Validate file type (JPEG/PNG/WebP)
    ├─ Validate file size (<5MB)
    └─ Pass to ModelService.predict_image()
         │
         ▼
    Validation OK
```

### 3. Roboflow API Call

```
ModelService._roboflow_workflow_inference()
    │
    ├─ Get credentials from config:
    │  ├─ api_key: 3a9NbVTSQxtUE07gyFNt
    │  ├─ workspace: tulus-prasetyo-9nvot
    │  └─ workflow: Detect and Classify
    │
    ├─ Build URL: https://detect.roboflow.com/workflows/{workspace}/{workflow}
    │
    ├─ POST with httpx.AsyncClient:
    │  ├─ query param: api_key={key}
    │  ├─ file: image_bytes
    │  └─ timeout: 30 seconds
    │
    └─ Response: {"predictions": [{...}]}
         │
         ▼
    200 OK: Parse response
    4xx/5xx: Raise HTTPException(502)
```

### 4. Response Parsing

```
_parse_workflow_response(data)
    │
    ├─ Extract: predictions = data.get("predictions", [])
    │
    ├─ Handle empty:
    │  ├─ if not predictions:
    │  │   └─ return {quality: "Unknown", confidence: 0}
    │  │
    │  └─ Continue
    │
    ├─ Get best: max(predictions, key="confidence")
    │
    ├─ Extract: label, confidence_decimal
    │
    └─ Call _map_quality(label, confidence)
         │
         ▼
    Map Quality
```

### 5. Quality Mapping

```
_map_quality(label, confidence)
    │
    ├─ Normalize: label.lower().replace("_", " ")
    │
    ├─ Check patterns:
    │  ├─ if "fresh" or "good" in label
    │  │   └─ quality="Fresh", recommendation="Siap dijual..."
    │  │
    │  ├─ elif "overripe" or "matang" in label
    │  │   └─ quality="Overripe", recommendation="Gunakan segera..."
    │  │
    │  ├─ elif "rotten" or "bad" in label
    │  │   └─ quality="Rotten", recommendation="Pisahkan..."
    │  │
    │  └─ else
    │      └─ quality="Unknown", recommendation="Perlu pemeriksaan..."
    │
    ├─ Check confidence:
    │  ├─ if confidence < 60:
    │  │   └─ recommendation = f"[LOW CONFIDENCE] {recommendation}..."
    │  │
    │  └─ Continue
    │
    └─ Return (quality, recommendation)
         │
         ▼
    PredictionData Created
```

### 6. Response to Flutter

```
API Response
{
  "status": "success",
  "data": {
    "fruit": "Banana",
    "quality": "Fresh|Rotten|Overripe|Unknown",
    "confidence": 95.2,
    "recommendation": "Siap dijual dengan kualitas terbaik"
  },
  "message": null
}
    │
    ▼
Flutter App
    │
    ├─ Show quality badge: "Fresh" ✅
    ├─ Show confidence: "95.2%"
    └─ Show recommendation: "Siap dijual dengan kualitas terbaik"
```

---

## Error Handling Flow

```
┌─ API Key Missing
│  └─ HTTPException(500, "Roboflow API key missing")
│
├─ Roboflow API Error
│  ├─ Status 4xx/5xx
│  └─ HTTPException(502, "Roboflow Workflow failed: {status}")
│
├─ Invalid JSON Response
│  └─ HTTPException(502, "Invalid response from Roboflow Workflow")
│
├─ Timeout (>30 sec)
│  └─ HTTPException(502, "Roboflow Workflow error: timeout")
│
├─ Empty Predictions
│  └─ PredictionData(quality="Unknown", confidence=0)
│
├─ Low Confidence (<60%)
│  └─ Append "[LOW CONFIDENCE]" to recommendation
│
└─ File Validation Error
   └─ HTTPException(400, "Invalid file type")
```

---

## Configuration & Environment

```
.env File
│
├─ ROBOFLOW_API_KEY=3a9NbVTSQxtUE07gyFNt
├─ ROBOFLOW_WORKSPACE=tulus-prasetyo-9nvot
├─ ROBOFLOW_WORKFLOW_NAME=Detect and Classify
├─ USE_ROBOFLOW_WORKFLOW=true
├─ MODEL_TYPE=roboflow
├─ HOST=0.0.0.0
├─ PORT=8000
└─ ...other settings
    │
    ▼
config.py (Settings class)
    │
    ├─ Loaded via get_settings()
    ├─ Singleton instance
    └─ Injected via FastAPI depends()
        │
        ▼
    ModelService.__init__()
        │
        ├─ api_key = settings.ROBOFLOW_API_KEY
        ├─ workspace = settings.ROBOFLOW_WORKSPACE
        ├─ workflow_name = settings.ROBOFLOW_WORKFLOW_NAME
        └─ use_workflow = settings.USE_ROBOFLOW_WORKFLOW
```

---

## File Structure

```
backend/
│
├── app/
│   ├── __init__.py
│   ├── main.py                    ← FastAPI app setup
│   ├── config.py                  ← Settings (Roboflow config)
│   │
│   ├── api/
│   │   ├── __init__.py
│   │   └── detect.py              ← POST /api/detect endpoint
│   │
│   ├── services/
│   │   ├── __init__.py
│   │   └── model_service.py       ← ⭐ Roboflow integration
│   │
│   ├── schemas/
│   │   ├── __init__.py
│   │   └── prediction.py          ← PredictionData, DetectResponse
│   │
│   └── utils/
│       ├── __init__.py
│       └── image_utils.py         ← File validation
│
├── .env                           ← ⭐ Roboflow credentials
├── .env.example                   ← Template
├── requirements.txt               ← Dependencies (httpx, etc)
│
└── README.md                      ← ⭐ Workflow documentation
```

---

## Sequence Diagram - Request to Response

```
Flutter          FastAPI          ModelService         Roboflow
  │                │                   │                 │
  │─ POST /api/detect ────────────────>│                 │
  │   (image)                          │                 │
  │                ├─ Validate file ─┐ │                 │
  │                │                <─┘                 │
  │                ├─ Call predict_image() ──────────>│ │
  │                │                                   │ │
  │                │                ├─ Read image    │ │
  │                │                │                │ │
  │                │                ├─ Build URL    │ │
  │                │                │                │ │
  │                │                ├─ POST request ────>│
  │                │                │                   │
  │                │                │                   │─ Process image
  │                │                │                   │
  │                │                │                   │ (Detect + Classify)
  │                │                │                   │
  │                │                │<─ Response ──────│
  │                │                │   {predictions[]} │
  │                │                │                   │
  │                │                ├─ Parse response   │
  │                │                │                   │
  │                │                ├─ Get best pred    │
  │                │                │                   │
  │                │                ├─ Map quality      │
  │                │                │                   │
  │                │                └─ Return          │
  │                │             PredictionData        │
  │                │<─ Response ─────────────────────┘
  │                │   {status, data}
  │<─ Response ───│
  │   {fruit, quality, confidence, recommendation}
  │
  ├─ Display quality badge
  ├─ Show confidence %
  └─ Display recommendation
```

---

## Quality Mapping Rules

```
Roboflow Class Input          Backend Processing          Output
─────────────────────────────────────────────────────────────
"fresh_banana"        ──┐
"good_banana"         ──┼─ Contains "fresh" or "good"
"segar_banana"        ──┤                                "Fresh" ✅
                      ──┤ Confidence > 0
                      ──┘ Recommendation: "Siap dijual..."

"overripe_banana"     ──┐
"matang_banana"       ──┼─ Contains "overripe" or "matang"
"terlalu_matang"      ──┤                             "Overripe" 🟡
                      ──┤ Confidence > 0
                      ──┘ Recommendation: "Gunakan segera..."

"rotten_banana"       ──┐
"bad_banana"          ──┼─ Contains "rotten" or "bad"
"busuk_banana"        ──┤                               "Rotten" ❌
                      ──┤ Confidence > 0
                      ──┘ Recommendation: "Pisahkan..."

(any other)           ──┐
(empty predictions)   ──┼─ No match or empty          "Unknown" ❓
(null/undefined)      ──┘ Confidence = 0
                         Recommendation: "Perlu pemeriksaan..."
```

---

**Architecture Version**: 1.0  
**Last Updated**: January 8, 2026  
**Status**: ✅ Production Ready
