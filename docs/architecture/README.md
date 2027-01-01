# System Architecture

CyberShield Women uses a three-tier architecture connecting a cross-platform Flutter client, Firebase cloud services, a Spring Boot REST API backed by MySQL, and a Python Flask + Tesseract OCR microservice.

```mermaid
flowchart LR
    User([User]) --> App[Flutter Mobile App]

    subgraph Cloud[Firebase Cloud Services]
        FAuth[Firebase Authentication]
        Firestore[(Cloud Firestore)]
    end

    subgraph BackendTier[Backend & Data Tier]
        API[Spring Boot REST API :8080]
        Sec[FirebaseAuthenticationFilter]
        MySQL[(MySQL Database)]
    end

    subgraph OcrTier[OCR Microservice Tier]
        Flask[Python Flask Service :5000]
        Tesseract[Tesseract OCR Engine]
    end

    Maps[Google Maps App / Deep Links]

    App -->|Sign In / ID Token| FAuth
    App -->|SOS Live State & History| Firestore
    App -->|Navigation Deep Links| Maps
    App -->|HTTPS / Bearer JWT| Sec
    Sec --> API
    API -->|Verify ID Token| FAuth
    API -->|JPA / Hibernate| MySQL
    API -->|Multipart Image /ocr| Flask
    Flask -->|Image Text Extraction| Tesseract
```

## Security Boundaries

1. **Client-Side Cryptography**: Evidence files are encrypted with **AES-256-CBC** and a fresh 16-byte random IV on the mobile device before upload. The AES key stays in `FlutterSecureStorage` and is never transmitted to Spring Boot.
2. **Stateless Token Verification**: Every `/api/**` endpoint (except `/api/health`) requires a valid Firebase ID token in the `Authorization: Bearer <token>` header, verified server-side by `FirebaseAuthenticationFilter`.
3. **Owner-Scoped Queries**: `IncidentController`, `EvidenceController`, `SosController`, and `UserController` derive the user UID strictly from the verified authentication principal and return `403 Forbidden` on cross-user ID lookups.
