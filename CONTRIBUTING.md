# Contributing to CyberShield Women

Thank you for your interest in contributing to **CyberShield Women**.

## Development Workflow

1. Fork the repository and create a feature branch from `main`:
   ```bash
   git checkout -b feat/your-feature-name
   ```
2. Copy configuration templates and never commit real credentials:
   - Copy `.env.example` to `.env`
   - Copy `mobile-app/lib/firebase_options.dart.example` to `mobile-app/lib/firebase_options.dart`
   - Copy `mobile-app/android/app/google-services.json.example` to `mobile-app/android/app/google-services.json`
   - Provide your own `backend/src/main/resources/firebase/serviceAccountKey.json`
3. Verify changes across the affected tier(s):
   - **Mobile app**: `flutter analyze` and `flutter test`
   - **Backend**: `mvn test`
   - **OCR service**: `python -m unittest test_app.py -v`
4. Ensure no sensitive keys, crash logs (`hs_err_pid*.log`), build outputs, or personal user data are staged before opening a pull request.
