<div align="center">

![CyberShield Women Banner](assets/banner.png)

# CyberShield Women – Integrated Women's Safety and Cybersecurity Platform

**Empowering Women Through Physical Safety and Digital Security.**

CyberShield Women is an integrated mobile safety and cybersecurity platform combining real-time emergency assistance, location-based safety utilities, rule-based phishing and scam analysis, OCR screenshot inspection, incident reporting, and client-side encrypted evidence management.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Spring Boot](https://img.shields.io/badge/Spring_Boot-4.1.1-6DB33F?style=for-the-badge&logo=springboot&logoColor=white)](https://spring.io/projects/spring-boot)
[![Java](https://img.shields.io/badge/Java-17-7C3AED?style=for-the-badge&logo=openjdk&logoColor=white)](https://adoptium.net)
[![Firebase](https://img.shields.io/badge/Firebase-Auth_%26_Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![MySQL](https://img.shields.io/badge/MySQL-8.x-0D9488?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com)
[![Python](https://img.shields.io/badge/Python-Flask_3.1-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://flask.palletsprojects.com)
[![Tesseract OCR](https://img.shields.io/badge/Tesseract-OCR-1E293B?style=for-the-badge&logo=tesseract&logoColor=2DD4BF)](https://github.com/tesseract-ocr/tesseract)
[![Encryption](https://img.shields.io/badge/AES--256--CBC-Client--Side-14B8A6?style=for-the-badge&logo=shield&logoColor=white)](#security-implementation)

[Overview](#project-overview) · [Features](#key-features) · [Architecture](#system-architecture) · [Getting Started](#getting-started--installation-and-setup) · [USB Device Setup](#running-cybershield-women-on-a-physical-android-device-usb-debugging) · [API Docs](#api-documentation) · [Screenshots](#application-screenshots) · [Troubleshooting](#troubleshooting)

</div>

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Problem Statement](#problem-statement)
3. [Proposed Solution](#proposed-solution)
4. [Project Objectives](#project-objectives)
5. [Key Features](#key-features)
6. [Technology Stack](#technology-stack)
7. [System Architecture](#system-architecture)
8. [Application Workflows](#application-workflows)
9. [Project Folder Structure](#project-folder-structure)
10. [Getting Started – Installation and Setup](#getting-started--installation-and-setup)
11. [Running CyberShield Women on a Physical Android Device (USB Debugging)](#running-cybershield-women-on-a-physical-android-device-usb-debugging)
12. [USB Execution Workflow](#usb-execution-workflow)
13. [Troubleshooting](#troubleshooting)
14. [Database Schema](#database-schema)
15. [API Documentation](#api-documentation)
16. [Security Implementation](#security-implementation)
17. [Application Screenshots](#application-screenshots)
18. [Testing and Validation](#testing-and-validation)
19. [Current Limitations](#current-limitations)
20. [Future Enhancements](#future-enhancements)
21. [Release Information](#release-information)
22. [Author](#author)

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
│   ├── mvnw / mvnw.cmd                 # Maven Wrapper 3.3.4 (only-script)
│   └── src/
│       ├── main/java/com/trojans/cybershield/
│       │   ├── config/                 # FirebaseConfig, SecurityConfig, GlobalExceptionHandler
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
│   ├── app.py                          # Flask entrypoint (:5000)
│   ├── requirements.txt                # Flask, flask-cors, Pillow, pytesseract
│   └── test_app.py                     # OCR service unit tests
├── database/
│   └── schema.sql                      # MySQL database and table definitions
├── docs/
│   ├── architecture/README.md
│   ├── screenshots/                    # Genuine Android emulator E2E screenshots
│   └── API_DOCUMENTATION.md
├── assets/
│   ├── banner.png                      # Repository README banner
│   └── social-preview.png              # 1280x640 GitHub social preview
├── .env.example
├── .gitignore
├── CONTRIBUTING.md
├── SECURITY.md
└── README.md
```

---

## Getting Started – Installation and Setup

CyberShield Women consists of **three runtime application components** plus **MySQL** and **Firebase**:

1. **Flutter Mobile Application** (`mobile-app/`, entrypoint `lib/main.dart`)
2. **Spring Boot Backend REST API** (`backend/`, port `8080`)
3. **Python Flask OCR Microservice** (`ocr-service/`, entrypoint `app.py`, port `5000`)

### Clone the Repository

```powershell
git clone https://github.com/vishnuu45/CyberShield-Women.git
cd CyberShield-Women
```

### Verified Prerequisites

| Tool / Component | Project Requirement / Verified Version | Notes |
| :--- | :--- | :--- |
| **Flutter SDK** | `3.x` *(verified with `3.44.9` stable)* | Ensure `flutter\bin` is in Windows `PATH` |
| **Dart SDK** | `^3.12.2` *(bundled with Flutter; verified `3.12.2`)* | Declared in [`mobile-app/pubspec.yaml`](mobile-app/pubspec.yaml) |
| **Android Studio & Android SDK** | Android SDK + Build Tools + Platform Tools | Required for Android build and device deployment |
| **Android Platform Tools (ADB)** | `1.0.41` *(verified `37.0.1`)* | Used for USB debugging and `adb reverse` |
| **Java JDK** | **Java 17** *(verified OpenJDK `17.0.20`)* | Declared in [`backend/pom.xml`](backend/pom.xml) (`Spring Boot 4.1.1`) |
| **Python** | `3.10+` *(verified `3.14.6` via `py`)* | Used by `ocr-service/` (`Flask 3.1.3`) |
| **Tesseract OCR** | Native binary on `PATH` *(verified `v5.5.3`)* | Required by `pytesseract` (`0.3.13`) |
| **MySQL Server** | `8.x`+ *(verified `MySQL Server 26.7.0`)* | Runs locally on `localhost:3306` |
| **Firebase Project** | Auth (Email/Password + Google) & Cloud Firestore | Client & Admin SDK configs are gitignored |

### Environment & Credential Configuration (No Secrets Committed)

Never commit real keys, passwords, or service account files. Local `.gitignore` excludes `.env`, `serviceAccountKey.json`, `google-services.json`, `firebase_options.dart`, and `application-local.properties`.

<details>
<summary>Expand Step-by-Step Local Configuration Templates (Firebase, MySQL, and .env)</summary>

1. **Create `.env` from template** (reference for all local variables):
   ```powershell
   Copy-Item .env.example .env
   ```
   Edit `.env` with your local `DB_PASSWORD`, `OCR_SERVICE_URL`, `FIREBASE_SERVICE_ACCOUNT_PATH`, and optional `GOOGLE_MAPS_API_KEY`.
   *(Note: Spring Boot reads OS environment variables directly or via `application-local.properties`; setting variables in PowerShell or creating `application-local.properties` ensures Spring Boot receives them.)*

2. **Configure Firebase Admin SDK (Backend)**:
   - In the Firebase Console, go to **Project Settings → Service accounts → Generate new private key**.
   - Save the downloaded JSON as `backend\src\main\resources\firebase\serviceAccountKey.json` (matching [`serviceAccountKey.example.json`](backend/src/main/resources/firebase/serviceAccountKey.example.json)), **or** store it elsewhere on disk and set `FIREBASE_SERVICE_ACCOUNT_PATH=file:C:/path/to/serviceAccountKey.json`.

3. **Configure Firebase Client SDK (Flutter Mobile App)**:
   - Option A *(Recommended)*: Run `flutterfire configure` inside `mobile-app/` to generate `lib/firebase_options.dart` and `android/app/google-services.json`.
   - Option B: Copy the repository templates and insert your Firebase project IDs and keys:
     ```powershell
     Copy-Item mobile-app\lib\firebase_options.dart.example mobile-app\lib\firebase_options.dart
     Copy-Item mobile-app\android\app\google-services.json.example mobile-app\android\app\google-services.json
     ```
   - Ensure **Email/Password** and **Google** sign-in providers are enabled under **Firebase Authentication → Sign-in method**, and **Cloud Firestore** is provisioned in your Firebase project.

</details>

---

### Running All Services (4 Separate PowerShell Terminals)

Start the services in order so MySQL and the OCR microservice are ready before Spring Boot and the Flutter mobile app make requests.

#### Terminal 1 – MySQL Database

Check the exact name of your installed MySQL Windows service first (service names vary by version, such as `MySQL80` or `MySQL267`), start it if stopped, create an application user, and apply [`database/schema.sql`](database/schema.sql):

```powershell
# 1. Discover your installed MySQL Windows service name
Get-Service | Where-Object { $_.Name -match 'mysql' }

# 2. Start the MySQL service if it is not Running (replace <ServiceName> with the exact name found above)
Start-Service -Name "<ServiceName>"

# 3. Load the database schema (prompts for your MySQL root password)
cmd /c "mysql -u root -p < database\schema.sql"
```

Create a dedicated least-privilege MySQL user if you have not already created one:

```sql
CREATE USER IF NOT EXISTS 'cybershield_user'@'localhost' IDENTIFIED BY 'REPLACE_WITH_STRONG_MYSQL_PASSWORD';
GRANT ALL PRIVILEGES ON cybershield_women.* TO 'cybershield_user'@'localhost';
FLUSH PRIVILEGES;
```

#### Terminal 2 – Python OCR Service (Port `5000`)

Ensure the native Tesseract OCR binary is installed and available on your `PATH` (for example, `C:\Program Files\Tesseract-OCR`). Then create the virtual environment, install [`ocr-service/requirements.txt`](ocr-service/requirements.txt), and run [`ocr-service/app.py`](ocr-service/app.py):

```powershell
cd ocr-service
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt

# Verify native Tesseract OCR binary is accessible
tesseract --version

# Start Flask OCR service (listens on http://0.0.0.0:5000 by default)
python app.py
```

Verify health from another terminal if needed: `Invoke-RestMethod http://127.0.0.1:5000/health` returns `{"service":"CyberShield OCR","status":"OK"}`.

#### Terminal 3 – Spring Boot Backend (Port `8080`)

Set your database password and Firebase credentials via environment variables (or copy [`application.properties.example`](backend/src/main/resources/application.properties.example) to gitignored `backend/src/main/resources/application-local.properties` and pass `--spring.profiles.active=local`). Then start the Spring Boot backend using the included Maven Wrapper (`mvnw.cmd`):

```powershell
cd backend

# Configure runtime credentials in the current PowerShell session
$env:DB_USERNAME = "cybershield_user"
$env:DB_PASSWORD = "REPLACE_WITH_STRONG_MYSQL_PASSWORD"
$env:OCR_SERVICE_URL = "http://127.0.0.1:5000"
$env:FIREBASE_SERVICE_ACCOUNT_PATH = "classpath:firebase/serviceAccountKey.json"

# Run with the included Maven Wrapper (downloads Apache Maven automatically on first run if needed)
.\mvnw.cmd spring-boot:run
```

If you already have Apache Maven (`3.9+`) installed globally on `PATH`, you can alternatively run:

```powershell
mvn spring-boot:run
```

The backend REST API listens on `http://127.0.0.1:8080`. Verify liveness via `Invoke-RestMethod http://127.0.0.1:8080/api/health`.

#### Terminal 4 – Flutter Mobile Application

Make sure `mobile-app/lib/firebase_options.dart` and `mobile-app/android/app/google-services.json` are configured locally before running:

```powershell
cd mobile-app
flutter pub get
flutter doctor
flutter devices
flutter run
```

- **Running on an Android Emulator**: Pass `--dart-define=API_BASE_URL=http://10.0.2.2:8080/api`, or configure `adb reverse tcp:8080 tcp:8080` so the default `http://127.0.0.1:8080/api` routes directly to the host backend.
- **Running on a Physical Android Phone via USB**: Follow the dedicated USB guide below.

---

## Running CyberShield Women on a Physical Android Device (USB Debugging)

Follow these steps to run CyberShield Women on a physical Android phone connected to your Windows laptop over USB.

### Step 1: Enable Developer Options on Your Android Phone

1. Open **Settings** on your Android device.
2. Scroll to **About phone** (or **About device** → **Version** on some OEM skins).
3. Tap **Build number** **7 times** until you see *"You are now a developer!"* (enter your device PIN if prompted).
4. Return to **Settings** → **System** → **Developer options** (or **Additional settings → Developer options**).
5. Enable **USB debugging**.

### Step 2: Connect the Phone via USB

1. Connect the Android phone to your Windows laptop using a data-capable USB cable.
2. Unlock your phone screen and accept the **"Allow USB debugging?"** RSA authorization prompt (optionally check *"Always allow from this computer"*).
3. Open a new Windows PowerShell terminal.

### Step 3: Verify the Connected Device

```powershell
adb devices
```

Confirm your device serial number appears with status **`device`**:

```text
List of devices attached
R58T12345AB    device
```

If it says `unauthorized`, unlock the phone and accept the USB debugging prompt. If no device appears, verify the USB cable supports data transfer and OEM/Google USB drivers are installed.

### Step 4: Configure USB Port Forwarding

Inspecting the actual codebase networking (`mobile-app/lib/services/api_service.dart` and `backend/src/main/java/com/trojans/cybershield/service/OcrBridgeService.java`):

- The Flutter app defaults `ApiService.baseUrl` to `http://127.0.0.1:8080/api`.
- The Flutter app **does not** call the Python Flask OCR service directly. Instead, Flutter uploads screenshots to Spring Boot (`POST http://127.0.0.1:8080/api/ocr/extract`), and Spring Boot calls Flask (`http://127.0.0.1:5000/ocr`) locally on your laptop.

Run **only** the backend reverse port mapping:

```powershell
adb reverse tcp:8080 tcp:8080
```

*(Because the Spring Boot-to-Flask OCR traffic stays strictly between localhost processes on your laptop, `adb reverse tcp:5000 tcp:5000` is unnecessary.)*

Verify the active forwarding rule:

```powershell
adb reverse --list
```

Expected output:

```text
UsbFfs tcp:8080 tcp:8080
```

**Why USB reverse forwarding is used**: `adb reverse tcp:8080 tcp:8080` tunnels localhost port `8080` on the Android phone over the USB cable to port `8080` on your Windows laptop. This lets the app communicate with Spring Boot securely via `127.0.0.1:8080` without requiring the phone and laptop to be on the same Wi-Fi network, avoiding campus/public Wi-Fi client isolation and firewall blocks.

### Step 5: Run Flutter on the Connected Phone

List detected devices to find your phone's device ID:

```powershell
cd mobile-app
flutter devices
```

Example output:

```text
SM A546E (mobile) • R58T12345AB • android-arm64 • Android 14 (API 34)
```

Launch the app targeting that exact device ID:

```powershell
flutter run -d <device-id>
```

Keep the USB cable connected throughout live testing so `adb reverse` remains active. *(If the USB cable disconnects and reconnects, re-run `adb reverse tcp:8080 tcp:8080`.)*

### Step 6: Verify the Application Features End to End

Ensure **Firebase** (configured in `mobile-app` & `backend`), **MySQL** (Terminal 1), **Flask OCR** (Terminal 2), and **Spring Boot** (Terminal 3) are all running before testing:

| Feature | How to Verify | Required Services |
| :--- | :--- | :--- |
| **Login & Registration** | Register a test email/password account, complete **Profile Setup**, logout, and sign back in | Firebase Auth + Cloud Firestore |
| **Dashboard** | Confirm safety stats (`Incidents Reported`, `Evidence Secured`) load after login | Spring Boot + MySQL + Firebase Auth |
| **Phishing URL Checker** | Test a clean HTTPS URL (`LOW`) and a suspicious URL like `http://paypal-verify-login.xyz/confirm` (`HIGH`) | Spring Boot + Firebase Auth |
| **Screenshot Scam Analyzer** | Pick or capture a screenshot containing text/URLs; confirm OCR text extraction, scam-pattern score, and URL check results | Spring Boot + Flask OCR + Tesseract + Firebase Auth |
| **Scam Call Analyzer** | Enter a caller number and scam description; tap **Analyze Call** and optionally **Submit Report** | Local rule engine (+ Spring Boot/MySQL for Submit Report) |
| **SOS Activation & History** | Add an emergency contact first, hold the SOS button for ~2s, verify SMS composer opens with Maps link (manual send), stop SOS, and check **SOS History** | GPS + Cloud Firestore (+ SMS app) |
| **Incident Reporting & My Incidents** | Select category, enter description, tap **Attach** GPS, submit, and inspect **My Incidents** | GPS + Spring Boot + MySQL + Firebase Auth |
| **Encrypted Evidence Vault** | Pick/capture an image, tap **Encrypt & Upload**, confirm success ID and encrypted entry under **Your Encrypted Evidence** | FlutterSecureStorage + Spring Boot + MySQL + Firebase Auth |
| **Nearby Police Stations** | Grant GPS permission and verify stations sort ascending by Haversine distance (`km away`) | Device GPS |
| **Safe Routes** | Grant GPS permission, copy share link, or tap **Route** to open Google Maps deep links | Device GPS + Google Maps |

---

## USB Execution Workflow

```mermaid
flowchart LR
    subgraph Laptop["Windows Laptop"]
        MySQL[("MySQL Database (:3306)")]
        OCR["Flask OCR Service (:5000) + Tesseract OCR"]
        SB["Spring Boot Backend (:8080)"]
    end

    USB["USB Cable (adb reverse tcp:8080 tcp:8080)"]

    subgraph Phone["Physical Android Phone"]
        App["Flutter Mobile App (http://127.0.0.1:8080/api)"]
    end

    App -->|"REST Requests + Firebase Bearer Token"| USB
    USB -->|"Forwarded Port 8080"| SB
    SB -->|"JPA Queries / Evidence Blobs"| MySQL
    SB -->|"POST /ocr (Multipart Image)"| OCR
```

---

## Troubleshooting

| Problem | Cause & Solution |
| :--- | :--- |
| **Flutter command not recognized** | Add `C:\src\flutter\bin` (or your Flutter SDK `\bin` path) to the Windows User/System `PATH` environment variable and open a new PowerShell window. |
| **Device not detected** | Ensure **Developer Options** and **USB debugging** are enabled on the phone, switch USB mode from *Charging only* to *File Transfer (MTP)*, and verify with `adb devices`. |
| **Device unauthorized** | Unlock the Android phone, tap **Allow** on the *"Allow USB debugging?"* popup, and re-run `adb devices`. |
| **Backend connection refused** | Verify Spring Boot (`.\mvnw.cmd spring-boot:run`) is running without errors on port `8080` and confirm `adb reverse tcp:8080 tcp:8080` is active. |
| **OCR unavailable** | Confirm Flask (`python app.py`) is running on port `5000`, `OCR_SERVICE_URL=http://127.0.0.1:5000` is set in Spring Boot, and `tesseract --version` works in PowerShell (`PATH` includes `C:\Program Files\Tesseract-OCR`). |
| **MySQL connection failed** | Verify the MySQL Windows service (`Get-Service *mysql*`) is `Running`, `database/schema.sql` has been applied, and `DB_USERNAME` / `DB_PASSWORD` match your local MySQL user. |
| **USB forwarding unavailable** | Unplug/reconnect the USB cable, verify `adb devices` shows `device`, and re-run `adb reverse tcp:8080 tcp:8080`. |
| **Firebase initialization failed** | Confirm `backend/src/main/resources/firebase/serviceAccountKey.json` (or `FIREBASE_SERVICE_ACCOUNT_PATH`) exists for Spring Boot, and `mobile-app/lib/firebase_options.dart` + `mobile-app/android/app/google-services.json` exist for Flutter. |
| **Flutter dependencies fail** | Run `flutter pub get` inside `mobile-app/`; if stale caches fail, run `flutter clean` followed by `flutter pub get`. |
| **`401 Unauthorized` on API calls** | Ensure the user is signed in through Firebase Auth on the mobile app, the device clock is accurate, and both mobile and backend point to the same Firebase project (`cybershield-women`). |

### Diagnostic Commands

Run these commands in PowerShell to inspect your local environment and connectivity:

```powershell
flutter doctor -v
flutter devices
adb devices
adb reverse --list
Test-NetConnection localhost -Port 8080
Test-NetConnection localhost -Port 5000
```

---

## Database Schema

MySQL table definitions live in [`database/schema.sql`](database/schema.sql) and correspond to the JPA entities in `backend/src/main/java/com/trojans/cybershield/model/`:

| Table | Primary Key | Purpose |
| :--- | :--- | :--- |
| `users` | `firebase_uid` | User profile metadata and emergency contact numbers |
| `incidents` | `id` | Categorized incident reports with coordinates and `OPEN` status |
| `evidence_meta` | `id` | Encrypted evidence metadata, Base64 IV, and `LONGBLOB` ciphertext |
| `sos_alerts` | `id` | Backend SOS trigger logs with coordinates and `ACTIVE` status |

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
- **Strict Ownership Enforcement**: `EvidenceController`, `IncidentController`, `SosController`, and `UserController` derive the user UID solely from the verified security principal (`AuthUtils.requireUid`). Cross-user ID requests (`GET /api/evidence/{id}`, `GET /api/incidents/{id}`) return `403 Forbidden`, handled cleanly by `GlobalExceptionHandler` and `SecurityConfig`.
- **Client-Side AES-256-CBC Encryption**: `EncryptionService` generates a random 256-bit key stored in `FlutterSecureStorage` and encrypts evidence bytes using a fresh 16-byte random IV per file before upload. The backend never receives the plaintext file or encryption key.
- **Secret Exclusion**: Firebase service account keys, client configs, `.env`, database credentials, crash dumps, and backup artifacts are excluded via `.gitignore`.

See [`SECURITY.md`](SECURITY.md) for the complete security architecture, known limitations, and vulnerability reporting guidelines.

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

### Commands for Local Verification

Developers cloning this repository can run the test suites independently after setting up local prerequisites (and configuring local Firebase client files for Flutter):

**Flutter (`mobile-app/`):**
```powershell
cd mobile-app
flutter analyze
flutter test
```

**Spring Boot Backend (`backend/`):**
```powershell
cd backend
.\mvnw.cmd test
```
*(Or `mvn test` if Apache Maven is installed globally.)*

**Python OCR Service (`ocr-service/`):**
```powershell
cd ocr-service
.\.venv\Scripts\Activate.ps1
python -m unittest test_app.py -v
```
*(Or `python -m unittest` to auto-discover `test_app.py` inside `ocr-service/`.)*

### Latest Verified Project Results (Commit `a728323`)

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

## Release Information

- **Current Release Tag**: [`v1.0.0-prototype`](https://github.com/vishnuu45/CyberShield-Women/releases/tag/v1.0.0-prototype) *(Pre-release)*
- **Release Scope**: Includes source code archives verified across unit, security MockMvc, static analysis, and live Android emulator tests. Pre-built APKs are intentionally excluded from public releases so private Firebase project configurations are never redistributed.

---

## Author

**K S Vishnu Vardhan**
