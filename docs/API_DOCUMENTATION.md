# CyberShield Women – API Documentation

All backend REST endpoints are served by the **Spring Boot** application (`server.port` defaults to `8080`) under `/api`.

---

## Authentication

All `/api/**` endpoints except `GET /api/health` require a valid Firebase Authentication ID token in the HTTP `Authorization` header:

```http
Authorization: Bearer <FIREBASE_ID_TOKEN>
```

- Missing or invalid tokens return `401 Unauthorized`:
  ```json
  {
    "error": "Unauthorized",
    "message": "Authentication required"
  }
  ```
- Accessing another user's private record returns `403 Forbidden`.

---

## 1. Health Check

### `GET /api/health`
Public liveness endpoint.

**Response (`200 OK`)**:
```json
{
  "status": "OK",
  "service": "CyberShield Women Backend"
}
```

---

## 2. Phishing URL Check

### `POST /api/phishing/check`
Evaluates a URL using rule-based cybersecurity indicators in `PhishingCheckService`.

> **Advisory Notice**: Risk scores and verdicts (`LOW`, `MEDIUM`, `HIGH`) are heuristic indicators and do not guarantee whether a site is safe or malicious.

**Request Body (`application/json`)**:
```json
{
  "url": "http://paypal-verify-login.xyz/confirm"
}
```

**Response (`200 OK`)**:
```json
{
  "url": "http://paypal-verify-login.xyz/confirm",
  "riskScore": 65,
  "verdict": "HIGH",
  "reasons": [
    "Uses a high-risk top-level domain (.xyz)",
    "Impersonates the brand 'paypal' using a look-alike domain",
    "Does not use HTTPS encryption"
  ],
  "contentCategory": null
}
```

- Blank/missing `url` returns `400 Bad Request`.

---

## 3. Screenshot OCR Extraction

### `POST /api/ocr/extract`
Forwards an uploaded image (`multipart/form-data`) from Spring Boot (`OcrBridgeService`) to the Python Flask OCR service (`POST /ocr`).

**Request (`multipart/form-data`)**:
- `file`: Image file (max 20 MB configured in Spring Boot)

**Response (`200 OK`)**:
```json
{
  "extractedText": "Congratulations! You won 50 lakhs. Share OTP at http://claim-prize.xyz"
}
```

---

## 4. Encrypted Evidence Vault

### `POST /api/evidence`
Stores client-side **AES-256-CBC** encrypted evidence bytes and metadata in MySQL (`evidence_meta`). The `ownerUid` is strictly bound to the verified Firebase UID.

**Request (`multipart/form-data`)**:
- `file`: Encrypted evidence bytes file
- `iv`: Base64-encoded 16-byte initialization vector
- `fileType`: Media label (e.g., `IMAGE`)

**Response (`200 OK`)**:
```json
{
  "id": 1,
  "fileName": "cybershield_evidence_1735712000.enc"
}
```

### `GET /api/evidence/mine`
Returns evidence metadata records belonging to the authenticated user.

**Response (`200 OK`)**:
```json
[
  {
    "id": 1,
    "fileName": "cybershield_evidence_1735712000.enc",
    "fileType": "IMAGE",
    "uploadedAt": "2027-01-01T12:00:00"
  }
]
```

### `GET /api/evidence/{id}`
Retrieves encrypted evidence payload and IV for the given `id`. Verifies `ownerUid == authenticatedUid` (`403 Forbidden` otherwise; `404 Not Found` if missing).

**Response (`200 OK`)**:
```json
{
  "id": 1,
  "fileName": "cybershield_evidence_1735712000.enc",
  "fileType": "IMAGE",
  "iv": "dGVzdGl2MTIzNDU2Nzg5MA==",
  "encryptedDataBase64": "..."
}
```

---

## 5. Incident Reporting

### `POST /api/incidents`
Creates an incident record bound to the authenticated Firebase UID with initial status `OPEN`.

**Request Body (`application/json`)**:
```json
{
  "category": "PHISHING",
  "description": "Received fraudulent KYC verification message.",
  "latitude": 12.9716,
  "longitude": 79.1594
}
```

**Response (`200 OK`)**:
```json
{
  "id": 10,
  "reportedByUid": "firebase-uid",
  "category": "PHISHING",
  "description": "Received fraudulent KYC verification message.",
  "latitude": 12.9716,
  "longitude": 79.1594,
  "status": "OPEN",
  "createdAt": "2027-01-01T12:05:00"
}
```

### `GET /api/incidents/mine`
Lists all incidents reported by the authenticated user.

### `GET /api/incidents/{id}`
Fetches a single incident by ID after verifying `reportedByUid == authenticatedUid` (`403 Forbidden` on cross-user access, `404 Not Found` if absent).

---

## 6. SOS Alerts (Backend Record)

### `POST /api/sos/trigger`
Records a backend SOS alert bound to the authenticated Firebase UID with status `ACTIVE`.

> Note: Real-time live coordinate tracking and SOS history in the mobile app primarily use Cloud Firestore (`sos_alerts` and `sos_history` collections), while `POST /api/sos/trigger` provides the MySQL-backed REST endpoint.

**Request Body (`application/json`)**:
```json
{
  "latitude": 12.9716,
  "longitude": 79.1594
}
```

---

## 7. User Profile

### `POST /api/users/profile`
Saves or updates the authenticated user's MySQL profile (`users` table) bound to their verified Firebase UID.

### `GET /api/users/profile`
Retrieves the authenticated user's MySQL profile record.

---

## 8. Python Flask OCR Microservice (Internal, Port `5000`)

Called internally by Spring Boot `OcrBridgeService` (`ocr.service.url=http://127.0.0.1:5000`).

- `GET /health` → `{"status": "OK", "service": "CyberShield OCR"}`
- `POST /ocr` (`multipart/form-data` field `image`) → `{"success": true, "text": "..."}`
