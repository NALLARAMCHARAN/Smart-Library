# Smart Library Management System

Offline-first Flutter Android application. All operational data is stored locally in SQLite.

## Demo accounts
- Admin: `admin` / `Admin@123`
- Librarian: `librarian` / `Lib@123`
- Student: `student` / `Student@123`

Passwords are SHA-256 hashed locally. Change demo passwords before real deployment.

## Build
```bash
flutter pub get
flutter run
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## GitHub Actions
Push this repository to GitHub. The workflow at `.github/workflows/android-apk.yml` builds a release APK and uploads it as an Actions artifact.

## Notes
- QR scanning uses the device camera and works offline.
- Camera permission is declared in AndroidManifest.xml.
- SQLite records remain on the device and survive app restarts.
- This is an academic demonstration baseline. Test on the target Android device before submission.
