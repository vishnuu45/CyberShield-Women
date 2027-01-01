<div align="center">

![CyberShield Women Banner](assets/banner.png)

# CyberShield Women – Integrated Women's Safety and Cybersecurity Platform

**Empowering Women Through Physical Safety and Digital Security.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Spring Boot](https://img.shields.io/badge/Spring_Boot-4.1.1-6DB33F?style=for-the-badge&logo=springboot&logoColor=white)](https://spring.io/projects/spring-boot)
[![Java](https://img.shields.io/badge/Java-17-7C3AED?style=for-the-badge&logo=openjdk&logoColor=white)](https://adoptium.net)
[![Firebase](https://img.shields.io/badge/Firebase-Auth_%26_Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![MySQL](https://img.shields.io/badge/MySQL-8.x-0D9488?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com)
[![Python](https://img.shields.io/badge/Python-Flask_3.1-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://flask.palletsprojects.com)
[![Tesseract OCR](https://img.shields.io/badge/Tesseract-OCR-1E293B?style=for-the-badge&logo=tesseract&logoColor=2DD4BF)](https://github.com/tesseract-ocr/tesseract)
[![Encryption](https://img.shields.io/badge/AES--256--CBC-Client--Side-14B8A6?style=for-the-badge&logo=shield&logoColor=white)](#security-implementation)

</div>

---

## Project Overview

CyberShield Women is an integrated mobile application designed to enhance women's physical and digital safety. The platform combines emergency assistance, location-based safety services, cybersecurity threat assessment, incident reporting, and encrypted digital evidence management within a unified application.

Built using modern mobile development and backend technologies, CyberShield Women provides accessible tools for identifying suspicious digital activities, preserving evidence, and assisting users during potentially unsafe situations.

The project demonstrates practical applications of full-stack development, cybersecurity, REST API integration, optical character recognition, cryptography, database management, and mobile application development.

---

## Problem Statement

Personal safety emergencies and digital threats (such as phishing links, fraudulent job/lottery messages, impersonation calls, and online harassment) are often handled across fragmented tools. During high-stress situations, users frequently lack a unified, accessible application that supports rapid location sharing, suspicious link/message evaluation, incident logging, and secure preservation of digital evidence before files are lost or tampered with.

---

## Proposed Solution

CyberShield Women integrates physical safety workflows and rule-based cybersecurity utilities into a single mobile platform backed by a secured REST API and OCR microservice:

1. **Physical Safety Assistance**: Hold-to-activate SOS tracking via Cloud Firestore, pre-filled emergency SMS preparation, trusted emergency contact management, Google Maps deep-link navigation, and Haversine-ranked nearby police stations.
2. **Digital Threat Analysis**: Explainable rule-based phishing URL scoring (`Spring Boot`), OCR text extraction from suspicious screenshots (`Spring Boot` -> `Flask` -> `Tesseract OCR`) with scam-pattern scanning and URL checking, plus rule-based scam call description evaluation.
3. **Protected Evidence & Reporting**: Authenticated incident reporting (`MySQL`) and client-side **AES-256-CBC** evidence encryption prior to server storage.

---

## Project Objectives

- Provide a unified cross-platform mobile interface (`Flutter`) for physical emergency response and cybersecurity defense.
- Deliver transparent, explainable threat indicators for suspicious URLs, scam screenshots, and fraudulent call descriptions.
- Preserve sensitive digital evidence using client-side **AES-256-CBC** encryption so plaintext evidence bytes are never stored on the server.
- Enforce Firebase Authentication ID token verification and strict user-ownership checks across all backend API endpoints.
- Support multilingual accessibility (`English`, `Telugu`, `Tamil`) and Light/Dark themes.

---

## Key Features

### Physical Safety & Emergency Tools

| Feature | Implementation & Behavior |
| :--- | :--- |
| **Emergency SOS** | Press-and-hold (1.8s) activation captures GPS coordinates via `geolocator`, creates/updates live SOS status in Cloud Firestore (`sos_alerts` and `sos_history`), and opens the device's default SMS app pre-filled with a Google Maps coordinate link for the primary emergency contact. **Note: The user must manually press Send in the SMS app.** |
| **Emergency Contact Management** | Stores trusted emergency contacts locally in `FlutterSecureStorage` (`emergency_contacts_list`), mirroring the primary contact for rapid SOS SMS preparation. |
| **SOS History** | Fetches the authenticated user's past and active SOS records from Cloud Firestore (`sos_history`) ordered newest-first. |
| **Safe Routes** | Retrieves the user's current coordinates, copies a shareable Google Maps location link to clipboard, and launches external Google Maps driving directions to configured safe destinations via deep links. *(An optional polyline directions screen in `safe_route_screen.dart` is available when `GOOGLE_MAPS_API_KEY` is provided.)* |
| **Nearby Police Stations** | Calculates distances from the user's live GPS location to the configured regional police station dataset using the **Haversine formula**, sorting closest-first with one-tap phone dialer (`tel:`) and Google Maps navigation links. |

### Cybersecurity & Evidence Tools

| Feature | Implementation & Behavior |
| :--- | :--- |
| **Phishing URL Detection** | `POST /api/phishing/check` evaluates URLs in `PhishingCheckService` across rule-based indicators (raw IPv4 hosts, high-risk TLDs, URL shorteners, look-alike brand domains, excessive subdomains/hyphens, `@` masking, non-HTTPS `http://`, length > 75, suspicious path keywords, plus a separate informational gambling category note). **The risk score (`0–100`) and verdict (`LOW` / `MEDIUM` / `HIGH`) are advisory only and do not guarantee whether a URL is safe or malicious.** |
| **Screenshot Scam Analyzer** | Lets users pick or capture a screenshot, uploads it to Spring Boot (`POST /api/ocr/extract`) -> Python Flask (`POST /ocr`) -> **Tesseract OCR**, scans extracted text for scam-language pattern groups (lottery/prize, urgency pressure, credential/financial phishing, fake job offers), and checks up to 5 extracted URLs against the phishing engine. |
| **Scam Call Analyzer** | Analyzes **user-entered** caller phone numbers and call descriptions locally against scam indicator groups (OTP/PIN requests, fake authority impersonation, urgent payment demands, fake KYC, account blocking threats, remote-access app requests, lottery scams) and optionally submits a `SUSPICIOUS_CALL` incident report. **Does not automatically record, intercept, or monitor phone calls.** |
| **Incident Reporting** | Submits categorized incidents (`HARASSMENT`, `CYBER_STALKING`, `PHISHING`, `PHYSICAL_THREAT`) with GPS coordinates via `POST /api/incidents`, and displays user-scoped reports via `GET /api/incidents/mine`. |
| **Encrypted Evidence Vault** | Encrypts selected/captured evidence files client-side with **AES-256-CBC** (`EncryptionService` + 256-bit key in `FlutterSecureStorage` + random 16-byte IV per upload) before multipart upload (`POST /api/evidence`) to Spring Boot and MySQL `LONGBLOB`. See [Security Implementation](#security-implementation) for scope and limitations. |
| **Cyber Awareness Hub & Utilities** | Provides expandable educational modules (phishing, password hygiene, digital privacy, cybercrime reporting links), a standalone password strength evaluator (`PasswordStrengthScreen`), and multilingual UI (`English`, `Telugu`, `Tamil`). |

---

## Technology Stack

| Technology | Purpose |
| :--- | :--- |
| **Flutter** | Cross-platform mobile application framework |
| **Dart** | Mobile application programming (`SDK ^3.12.2`) |
| **Spring Boot** | Backend REST API services (`4.1.1`) |
| **Java** | Backend application development (`Java 17`) |
| **Firebase Authentication** | Email/Password & Google Sign-In + server-side ID token verification |
| **Cloud Firestore** | User safety profiles, real-time SOS status, and SOS history |
| **MySQL** | Relational persistence for incidents, encrypted evidence metadata/blobs, SOS logs, and profiles |
| **Python** | OCR microservice runtime |
| **Flask** | Lightweight HTTP OCR microservice (`Flask 3.1.3`, `flask-cors 6.0.5`) |
| **Tesseract OCR** | Optical character recognition via `pytesseract` (`0.3.13`) and `Pillow` (`12.3.0`) |
| **AES-256-CBC** | Client-side evidence encryption (`encrypt` + `flutter_secure_storage`) |
| **Google Maps** | External turn-by-turn navigation via deep links (`url_launcher`) |
| **Haversine Formula** | Great-circle distance calculation to nearby police stations |
| **Git and GitHub** | Version control, security review, and repository hosting |

---

## System Architecture

See [`docs/architecture/README.md`](docs/architecture/README.md) for architecture details and [`SECURITY.md`](SECURITY.md) / [`CONTRIBUTING.md`](CONTRIBUTING.md) for security and contribution guidelines.

```mermaid
flowchart LR
    User(["User"]) --> App["Flutter Mobile App"]

    subgraph Cloud["Firebase Cloud Services"]
        FAuth["Firebase Authentication"]
        Firestore[("Cloud Firestore")]
    end

    subgraph BackendTier["Spring Boot Backend (:8080)"]
        Filter["FirebaseAuthenticationFilter"]
        API["REST Controllers & PhishingCheckService"]
        MySQL[("MySQL Database")]
    end

    subgraph OcrTier["Python OCR Microservice (:5000)"]
        Flask["Flask Service (/ocr)"]
        Tesseract["Tesseract OCR Engine"]
    end

    Maps["Google Maps App"]

    User --> App
    App -->|"Sign In / Fetch ID Token"| FAuth
    App -->|"SOS State & History"| Firestore
    App -->|"Deep Link Navigation"| Maps
    App -->|"REST Requests + Bearer Token"| Filter
    Filter -->|"Verify ID Token"| FAuth
    Filter --> API
    API -->|"Spring Data JPA"| MySQL
    API -->|"POST /ocr (Multipart Image)"| Flask
    Flask -->|"pytesseract"| Tesseract
```

---

## Application Workflows

### 1. Emergency SOS Workflow

See [`docs/architecture/README.md`](docs/architecture/README.md) for architecture details and [`SECURITY.md`](SECURITY.md) / [`CONTRIBUTING.md`](CONTRIBUTING.md) for security and contribution guidelines.

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter App
    participant GPS as Geolocator
    participant FS as Cloud Firestore
    participant SMS as Default SMS App

    User->>App: Hold SOS button for 1.8s
    App->>GPS: Request permission and current coordinates
    GPS-->>App: Return latitude and longitude
    App->>FS: Write ACTIVE status to sos_alerts and sos_history
    App->>GPS: Start continuous location stream
    loop While SOS active
        GPS-->>App: Updated coordinates
        App->>FS: Update sos_alerts coordinates
    end
    App->>SMS: Open SMS URI with pre-filled Maps link
    User->>SMS: Manually tap Send to dispatch SMS
```

### 2. Phishing URL Analysis Workflow

See [`docs/architecture/README.md`](docs/architecture/README.md) for architecture details and [`SECURITY.md`](SECURITY.md) / [`CONTRIBUTING.md`](CONTRIBUTING.md) for security and contribution guidelines.

```mermaid
flowchart TD
    A["User enters suspicious URL"] --> B["Flutter fetches Firebase ID Token"]
    B --> C["POST /api/phishing/check with Bearer Token"]
    C --> D["FirebaseAuthenticationFilter verifies token"]
    D --> E["PhishingCheckService parses URI and host"]
    E --> F["Evaluate 10 rule-based phishing indicators"]
    F --> G["Compute advisory score (0-100) and verdict (LOW / MEDIUM / HIGH)"]
    G --> H["Check separate informational gambling note"]
    H --> I["Return JSON verdict and triggered reasons"]
```

### 3. Screenshot Scam Analysis Workflow

See [`docs/architecture/README.md`](docs/architecture/README.md) for architecture details and [`SECURITY.md`](SECURITY.md) / [`CONTRIBUTING.md`](CONTRIBUTING.md) for security and contribution guidelines.

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter App
    participant SB as Spring Boot (:8080)
    participant Py as Flask OCR (:5000)
    participant Tess as Tesseract OCR

    User->>App: Capture or pick screenshot
    App->>SB: POST /api/ocr/extract (multipart file + Bearer Token)
    SB->>Py: POST /ocr (multipart image)
    Py->>Tess: image_to_string(image)
    Tess-->>Py: Extracted text
    Py-->>SB: JSON text response
    SB-->>App: Return extractedText
    App->>App: Scan text for scam-language keyword groups
    App->>SB: POST /api/phishing/check for extracted URLs (up to 5)
    SB-->>App: Risk verdicts and reasons
```

### 4. Encrypted Evidence Upload Workflow

See [`docs/architecture/README.md`](docs/architecture/README.md) for architecture details and [`SECURITY.md`](SECURITY.md) / [`CONTRIBUTING.md`](CONTRIBUTING.md) for security and contribution guidelines.

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter App
    participant KeyStore as FlutterSecureStorage
    participant SB as Spring Boot (:8080)
    participant DB as MySQL (evidence_meta)

    User->>App: Select or capture evidence image
    App->>KeyStore: Read or generate 256-bit AES key
    App->>App: Generate random 16-byte IV
    App->>App: Encrypt bytes with AES-256-CBC
    App->>App: Write Base64 ciphertext to temp .enc file
    App->>SB: POST /api/evidence (file, iv, fileType + Bearer Token)
    SB->>SB: Bind ownerUid to verified Firebase UID
    SB->>DB: Store encrypted LONGBLOB and IV
    DB-->>SB: Return saved evidence ID
    SB-->>App: Return ID and delete local temp file
```

### 5. Incident Reporting Workflow

See [`docs/architecture/README.md`](docs/architecture/README.md) for architecture details and [`SECURITY.md`](SECURITY.md) / [`CONTRIBUTING.md`](CONTRIBUTING.md) for security and contribution guidelines.

```mermaid
flowchart LR
    U["User selects category & enters description"] --> G["Attach GPS location"]
    G --> T["Attach Firebase ID Token"]
    T --> P["POST /api/incidents"]
    P --> S["Spring Boot binds reportedByUid = verified UID & status = OPEN"]
    S --> D[("MySQL incidents table")]
    D --> M["GET /api/incidents/mine returns owner-scoped reports"]
```

---

## Project Folder Structure

```text
CyberShield-Women/
├── mobile-app/                         # Flutter cross-platform application
│   ├── android/                        # Android Gradle & manifest config (+ google-services.json.example)
│   ├── ios/                            # iOS Runner configuration
│   ├── lib/
│   │   ├── main.dart                   # App entrypoint, AuthPage, DashboardPage, SafetyStatsStrip
│   │   ├── app_localization.dart       # English, Telugu, Tamil localization strings
│   │   ├── firebase_options.dart.example
│   │   ├── screens/                    # Feature UI screens (SOS, Phishing, OCR, Calls, Evidence, Incidents, etc.)
│   │   └── services/                   # ApiService, AuthService, EncryptionService, EvidenceService, FirestoreSosService, LocationService
│   ├── test/                           # Flutter unit tests
│   └── pubspec.yaml
├── backend/                            # Spring Boot 4.1.1 REST API (Java 17)
│   ├── pom.xml
│   ├── mvnw / mvnw.cmd
│   └── src/
│       ├── main/java/com/trojans/cybershield/
│       │   ├── config/                 # FirebaseConfig, SecurityConfig
│       │   ├── security/               # TokenVerifier, FirebaseTokenVerifierService, FirebaseAuthenticationFilter, AuthUtils
│       │   ├── controller/             # Health, Evidence, Incident, Ocr, Phishing, Sos, User controllers
│       │   ├── model/                  # AppUser, EvidenceMeta, Incident, SosAlert JPA entities
│       │   ├── repository/             # Spring Data JPA repositories
│       │   └── service/                # PhishingCheckService, OcrBridgeService
│       ├── main/resources/
│       │   ├── application.properties  # Environment-variable driven config
│       │   ├── application.properties.example
│       │   └── firebase/serviceAccountKey.example.json
│       └── test/java/com/trojans/cybershield/
│           ├── PhishingCheckServiceTest.java
│           └── SecurityAndOwnershipWebMvcTest.java
├── ocr-service/                        # Python Flask + Tesseract OCR microservice
│   ├── app.py
│   ├── requirements.txt
│   └── test_app.py
├── database/
│   └── schema.sql                      # MySQL database and table definitions
├── docs/
│   ├── architecture/README.md
│   ├── screenshots/                    # Genuine Android emulator E2E screenshots
│   └── API_DOCUMENTATION.md
├── assets/
│   ├── banner.png
│   └── social-preview.png
├── .env.example
├── .gitignore
├── CONTRIBUTING.md
├── SECURITY.md
└── README.md
```

---

## Installation and Configuration

### Prerequisites

- **Flutter SDK** (`3.x`, Dart `^3.12.2`)
- **Java JDK 17** and **Maven** (or included `./mvnw` wrapper)
- **MySQL 8.x**
- **Python 3.10+** and **Tesseract OCR** binary installed (`tesseract` on system PATH)
- **Firebase Project** with Email/Password + Google Sign-In enabled and Cloud Firestore active

### 1. Environment Configuration

Copy `.env.example` to `.env` (never commit `.env`) and populate your values:

```bash
cp .env.example .env
```

### 2. Database Setup (MySQL)

Run the schema script in [`database/schema.sql`](database/schema.sql) and create a dedicated MySQL user with least-privilege permissions on `cybershield_women`.

```bash
mysql -u root -p < database/schema.sql
```

### 3. Backend Setup (Spring Boot)

1. Place your Firebase Admin private key JSON at `backend/src/main/resources/firebase/serviceAccountKey.json` *(or set `FIREBASE_SERVICE_ACCOUNT_PATH`)* — see [`serviceAccountKey.example.json`](backend/src/main/resources/firebase/serviceAccountKey.example.json).
2. Export database credentials (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`).
3. Start the backend server:
   ```bash
   cd backend
   ./mvnw spring-boot:run
   ```
   The API listens on `http://127.0.0.1:8080`.

### 4. Python OCR Service Setup

```bash
cd ocr-service
python -m venv venv
# Windows PowerShell: .\venv\Scripts\Activate.ps1
# macOS/Linux: source venv/bin/activate
pip install -r requirements.txt
python app.py
```

Ensure `tesseract` is installed and reachable on your system `PATH`. The Flask OCR service listens on `http://127.0.0.1:5000`.

### 5. Flutter Application Setup

1. Configure Firebase client files (ignored by Git):
   - Run `flutterfire configure` inside `mobile-app/`, **or** copy `mobile-app/lib/firebase_options.dart.example` -> `mobile-app/lib/firebase_options.dart` and `mobile-app/android/app/google-services.json.example` -> `mobile-app/android/app/google-services.json` with your Firebase project values.
2. Install packages and run:
   ```bash
   cd mobile-app
   flutter pub get
   # For USB-connected physical Android device pointing to localhost:8080:
   adb reverse tcp:8080 tcp:8080
   flutter run
   ```
   For an Android emulator, pass `--dart-define=API_BASE_URL=http://10.0.2.2:8080/api`.

---

## API Documentation

| Method | Endpoint | Auth Required | Purpose |
| :--- | :--- | :---: | :--- |
| `GET` | `/api/health` | No | Backend liveness check |
| `POST` | `/api/phishing/check` | Yes (Bearer) | Analyze URL with rule-based phishing indicators |
| `POST` | `/api/ocr/extract` | Yes (Bearer) | Forward image to Flask/Tesseract OCR service |
| `POST` | `/api/evidence` | Yes (Bearer) | Store client-side encrypted evidence file & IV |
| `GET` | `/api/evidence/mine` | Yes (Bearer) | List evidence metadata owned by caller |
| `GET` | `/api/evidence/{id}` | Yes (Bearer) | Retrieve encrypted evidence & IV (owner-verified) |
| `POST` | `/api/incidents` | Yes (Bearer) | Submit incident report bound to caller UID |
| `GET` | `/api/incidents/mine` | Yes (Bearer) | List incident reports owned by caller |
| `GET` | `/api/incidents/{id}` | Yes (Bearer) | Fetch single incident report (owner-verified) |
| `POST` | `/api/sos/trigger` | Yes (Bearer) | Persist SOS alert event in MySQL |
| `POST` / `GET` | `/api/users/profile` | Yes (Bearer) | Save or retrieve MySQL user profile |

Full request/response payloads are documented in [`docs/API_DOCUMENTATION.md`](docs/API_DOCUMENTATION.md).

---

## Security Implementation

- **Firebase ID Token Verification**: `FirebaseAuthenticationFilter` validates `Authorization: Bearer <idToken>` headers against Firebase Admin SDK (`TokenVerifier`), returning `401 Unauthorized` for missing or invalid tokens.
- **Strict Ownership Enforcement**: `EvidenceController`, `IncidentController`, `SosController`, and `UserController` derive the user UID solely from the verified security principal (`AuthUtils.requireUid`). Cross-user ID requests (`GET /api/evidence/{id}`, `GET /api/incidents/{id}`) return `403 Forbidden`.
- **Client-Side AES-256-CBC Encryption**: `EncryptionService` generates a random 256-bit key stored in `FlutterSecureStorage` and encrypts evidence bytes using a fresh 16-byte random IV per file before upload. The backend never receives the plaintext file or encryption key.
- **Secret Exclusion**: Firebase service account keys, client configs, `.env`, database credentials, crash dumps, and backup artifacts are excluded via `.gitignore`.

See [`SECURITY.md`](SECURITY.md) for the complete security architecture and vulnerability reporting guidelines.

---

## Application Screenshots

Genuine screenshots captured on a `Pixel_7` Android 14 emulator connected to live Firebase Auth, Cloud Firestore, Spring Boot, MySQL, and Python Flask + Tesseract OCR services using synthetic demonstration data.

### Authentication, Dashboard & Personal Safety

| Login / Registration | Safety Dashboard | Emergency SOS (Ready) | Emergency SOS (Active) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_login_screen.png" alt="Login Screen" width="210"/> | <img src="docs/screenshots/02_dashboard.png" alt="Safety Dashboard" width="210"/> | <img src="docs/screenshots/11_sos_emergency.png" alt="SOS Ready" width="210"/> | <img src="docs/screenshots/11_sos_active.png" alt="SOS Active" width="210"/> |
| Firebase Auth sign-in & registration | Categorized safety & cyber tools | Press-and-hold (1.8s) SOS activation | Live Firestore tracking active |

| SOS History | Emergency Contacts | Nearby Police Stations | Safe Routes |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/12_sos_history.png" alt="SOS History" width="210"/> | <img src="docs/screenshots/06_emergency_contacts.png" alt="Emergency Contacts" width="210"/> | <img src="docs/screenshots/13_nearby_police_stations.png" alt="Nearby Police Stations" width="210"/> | <img src="docs/screenshots/14_safe_routes.png" alt="Safe Routes" width="210"/> |
| Resolved SOS alert from Firestore | Primary contact mirrored for SMS | Haversine distance ranking & quick dial | GPS location sharing & Maps routes |

### Cybersecurity Tools, Evidence Vault & Reporting

| Phishing URL Checker | Screenshot Scam Analyzer | Scam Call Analyzer | Encrypted Evidence Vault |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/03_phishing_checker.png" alt="Phishing URL Checker" width="210"/> | <img src="docs/screenshots/07_screenshot_scam_analyzer.png" alt="Screenshot Scam Analyzer" width="210"/> | <img src="docs/screenshots/04_scam_call_analyzer.png" alt="Scam Call Analyzer" width="210"/> | <img src="docs/screenshots/08_evidence_vault.png" alt="Evidence Vault" width="210"/> |
| Advisory score (`80% HIGH`) & reasons | Tesseract OCR + scam & URL analysis | Rule-based call pattern scoring | Client-side AES-256-CBC upload (`#8`) |

| Report Incident | My Incidents | Cyber Awareness Hub | Settings & About |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/09_report_incident.png" alt="Report Incident" width="210"/> | <img src="docs/screenshots/10_my_incidents.png" alt="My Incidents" width="210"/> | <img src="docs/screenshots/05_awareness_hub.png" alt="Awareness Hub" width="210"/> | <img src="docs/screenshots/15_settings.png" alt="Settings" width="210"/> |
| GPS coordinates attached (`12.9716, 79.1594`) | MySQL-persisted incident reports | Expandable cyber safety guides | Profile, language & theme settings |

<details>
<summary>View About Screen Screenshot</summary>

<p align="center">
  <img src="docs/screenshots/16_about.png" alt="About CyberShield Women" width="240"/>
</p>

</details>

---

## Testing and Validation

Verification performed across automated unit/MockMvc suites, static analysis, Android APK compilation, and live end-to-end tests:

| Check / Layer | Scope & Command | Observed Result |
| :--- | :--- | :--- |
| **Spring Boot Unit & Security Tests** | `mvn test` (`PhishingCheckServiceTest`, `SecurityAndOwnershipWebMvcTest`) | **12 passed, 0 failed** (`401` unauthenticated/invalid token, `403` cross-user isolation, `404` missing records, `200` owner-scoped CRUD with mocked repos/`TokenVerifier`) |
| **Python OCR Unit Tests** | `python -m unittest test_app.py -v` | **3 passed, 0 failed** (`/health`, `/ocr` 400 validation, `/ocr` extraction with mocked `pytesseract`) |
| **Flutter Static Analysis** | `flutter analyze` | **0 issues found** (all 54 informational lints resolved) |
| **Flutter Unit Tests** | `flutter test` | **1 passed** (AES-256-CBC encrypt/decrypt byte roundtrip) |
| **Android APK Build** | `flutter build apk --debug` | **Succeeded** (`app-debug.apk` built locally; excluded from GitHub Releases so Firebase client config is not redistributed in binaries) |
| **Live Full-Stack E2E API Suite** | Live Firebase Auth + Spring Boot + MySQL + Flask + Tesseract `v5.5.3` | **8/8 checks passed** (`401` unauthenticated, Firebase token verification, profile persistence, phishing `LOW`/`HIGH`, live OCR extraction, incident CRUD + `403` cross-user block, evidence upload/download + `403` cross-user block, SOS trigger) |
| **Live Android Emulator E2E UI** | `Pixel_7` (Android 14) via `adb` + `adb reverse tcp:8080` | Verified registration, profile setup, login, SOS hold & Firestore history, contacts, Haversine police stations, safe routes, phishing check, OCR screenshot analyzer, scam call analyzer, incident reporting, AES-256-CBC evidence upload, awareness hub, and settings using synthetic data |

---

## Current Limitations

- **Manual SMS Dispatch**: Emergency SOS opens the system SMS composer with coordinates pre-filled; the user must manually press Send.
- **Heuristic Threat Scoring**: Phishing URL detection, screenshot scam text detection, and scam call evaluation are rule/keyword-based and advisory only.
- **No Call Recording/Monitoring**: Scam Call Analyzer relies on manually entered descriptions due to Android OS call-recording restrictions.
- **Static Regional Datasets**: Nearby Police Stations (`_stations`) and Safe Route quick destinations use a curated regional coordinate list rather than a live Places API search.
- **Device-Local AES Key & Unconnected UI Viewer**: The AES-256 key is stored locally on the device (`FlutterSecureStorage`) without key backup/escrow or AES-GCM integrity tags; while backend `GET /api/evidence/{id}` and `EvidenceService.downloadEvidence` support retrieval and decryption, the Evidence Vault screen currently lists uploaded metadata without an in-app decrypted preview viewer.
- **Local Development HTTP**: Default `API_BASE_URL` uses `http://127.0.0.1:8080/api` for USB `adb reverse`; HTTPS/TLS and API rate limiting are required before public internet deployment.

---

## Future Enhancements

- Add an in-app decrypted evidence viewer/downloader UI and migrate client-side encryption to **AES-256-GCM** with authenticated integrity verification and optional passphrase-derived key backup.
- Integrate live Places/Overpass API queries for dynamic nationwide police station and safe-hub lookup.
- Deploy Spring Boot and Flask OCR behind TLS (`HTTPS`) with rate limiting and CI/CD test pipelines.
- Add end-to-end integration tests with MySQL Testcontainers and Firebase Emulator Suite.

---

## Author

**K S Vishnu Vardhan**
