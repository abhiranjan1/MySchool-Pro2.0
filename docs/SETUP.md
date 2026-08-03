# EduConnect Setup Guide

## Prerequisites

- Flutter SDK **3.24+** (tested on 3.44.8 / Dart 3.12)
- Android Studio or Xcode (for device builds)
- Chrome / emulator / physical device
- (Optional) Firebase CLI + FlutterFire CLI

```bash
flutter doctor
```

## 1. Clone & install

```bash
cd MySchool-Pro
flutter pub get
```

## 2. Run in demo mode (default)

Demo mode is enabled in `lib/core/constants/app_constants.dart`:

```dart
static const bool useDemoMode = true;
```

```bash
flutter run
```

No Firebase project is required. Use the credentials listed in the README.

## 3. Configure Firebase (production)

1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** (Email/Password + Phone).
3. Create a **Cloud Firestore** database.
4. Enable **Storage**, **Cloud Messaging**, **Analytics**, **Crashlytics**.
5. Install FlutterFire:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates `lib/firebase_options.dart`. Update `main.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

6. Set demo mode off:

```dart
static const bool useDemoMode = false;
```

7. Deploy rules:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

## 4. Android notes

- `minSdk` should be at least **23** for Firebase Auth phone / biometrics.
- Add SHA-1/SHA-256 to Firebase for Google Sign-In / Phone Auth.
- Internet permission is already present via Flutter plugins.

## 5. iOS notes

- Open `ios/Runner.xcworkspace` in Xcode.
- Add `GoogleService-Info.plist` via FlutterFire.
- Enable Push Notifications capability for FCM.
- Biometrics: add `NSFaceIDUsageDescription` to `Info.plist`.

## 6. Project structure map

| Path | Purpose |
|------|---------|
| `lib/core/` | Shared theme, router, widgets |
| `lib/domain/` | Business entities & contracts |
| `lib/data/` | Firebase/Hive implementations + mocks |
| `lib/presentation/` | UI + Riverpod |
| `firebase/` | Security rules & indexes |
| `docs/` | Documentation |

## 7. Recommended Firestore collections

`users`, `schools`, `students`, `parents`, `teachers`, `classes`, `sections`, `attendance`, `homework`, `assignments`, `exams`, `results`, `fees`, `payments`, `transport`, `buses`, `routes`, `library_books`, `issued_books`, `notices`, `events`, `holidays`, `leaves`, `staff`, `payroll`, `inventory`, `chat_rooms`, `messages`, `notifications`, `certificates`, `settings`, `audit_logs`

## 8. Testing

```bash
flutter analyze
flutter test
```

## 9. Build release

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ipa --release
```

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `flutter` not found | Add `C:\flutter\bin` to PATH |
| Firebase init fails | Keep `useDemoMode = true` until `firebase_options.dart` exists |
| Blank splash loop | Ensure auth leaves `AuthInitial` via `checkSession()` |
| Theme fonts offline | Google Fonts needs network on first run, or bundle fonts locally |
