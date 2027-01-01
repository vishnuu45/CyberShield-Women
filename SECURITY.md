# Security Policy

## Overview

CyberShield Women handles sensitive safety workflows including emergency SOS coordinates, incident reports, and client-side encrypted evidence files. Security and privacy protections are designed across the mobile client, REST API backend, and OCR microservice.

## Implemented Security Controls

1. **Authentication & Token Verification**
   - Mobile authentication is handled by Firebase Authentication (Email/Password and Google Sign-In).
   - Backend REST endpoints under `/api/**` (except `/api/health`) require a valid Firebase ID token supplied as an `Authorization: Bearer <idToken>` header.
   - `FirebaseAuthenticationFilter` validates tokens through `TokenVerifier` (`FirebaseAuth.getInstance().verifyIdToken(...)`) in stateless mode (`SessionCreationPolicy.STATELESS`) and rejects missing or invalid tokens with `401 Unauthorized`.

2. **Resource Ownership Enforcement**
   - `POST /api/incidents`, `POST /api/evidence`, `POST /api/sos/trigger`, and `POST/GET /api/users/profile` derive the acting user UID exclusively from the verified security principal (`Authentication`), ignoring any client-supplied UID fields.
   - `GET /api/incidents/{id}` and `GET /api/evidence/{id}` verify that the authenticated UID matches the record's `reportedByUid` or `ownerUid`, returning `403 Forbidden` on cross-user access attempts.

3. **Client-Side Evidence Encryption**
   - Before upload, `EncryptionService` encrypts file bytes on the device using **AES-256-CBC** (`encrypt` package) with a 256-bit key generated via `Random.secure()` and stored in `FlutterSecureStorage` (`Android Keystore` / `iOS Keychain` backed).
   - Each encryption operation generates a fresh 16-byte random initialization vector (`IV`), stored alongside the ciphertext in MySQL `LONGBLOB`.
   - The backend stores ciphertext bytes and never receives the AES encryption key.

4. **Secret Management**
   - Firebase Admin service account keys (`serviceAccountKey.json`), Firebase client configuration (`google-services.json`, `firebase_options.dart`), `.env` files, keystores, and database credentials are excluded via `.gitignore`.
   - Spring Boot reads database credentials and service paths from environment variables defined in `.env.example`.

## Known Security Limitations

- **Single-Device Key Storage**: Because the AES-256 key resides in device-local `FlutterSecureStorage` without key backup/escrow, encrypted evidence cannot be decrypted if the app is uninstalled or moved to another device without backing up or exporting the key.
- **Transport Encryption in Local Dev**: Local development defaults to `http://127.0.0.1:8080/api` (intended for USB `adb reverse` testing). Production deployments must enforce HTTPS/TLS in front of both Spring Boot and the Flask OCR service.
- **No Ciphertext Integrity Tag (AES-CBC)**: Current implementation uses AES-256-CBC rather than AES-GCM; authenticating ciphertext integrity (HMAC or AEAD) is recommended as a future hardening step.
- **Rate Limiting & Production Readiness**: API rate limiting and abuse throttling are not yet enabled at the Spring Boot layer, and TLS termination is deferred to deployment infrastructure. As a result, this repository should be treated as a **verified prototype** rather than production-hardened without adding TLS, rate limiting, AES-GCM, and key recovery.
- **Structured Error Handling**: `GlobalExceptionHandler` handles `ResponseStatusException` directly and `SecurityConfig` permits `DispatcherType.ERROR` / `/error` so `403 Forbidden` and `404 Not Found` ownership/lookup responses are never masked by `401 Unauthorized` on servlet error dispatches.

## Reporting a Vulnerability

If you discover a security vulnerability, please do not open a public issue with exploit details or sensitive credentials. Contact the project author (**K S Vishnu Vardhan**) privately or report via GitHub Security Advisories on this repository.
