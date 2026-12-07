# EduConnect

Production-oriented **School Management System** for Android & iOS, built with Flutter (Clean Architecture + MVVM), Riverpod, GoRouter, Hive, and Firebase.

## Features (Phase 1 foundation)

- Role-based access: Admin, Principal, Teacher, Student, Parent, Accountant, Librarian, Transport Manager
- Email login, phone OTP login (real Firebase Phone Auth once configured), forgot password, demo credentials
- Material 3 theme with light/dark mode (teal / navy / amber)
- English + Hindi locale plumbing
- Responsive shells (phone bottom nav / tablet navigation rail)
- Admin ERP modules — students, teachers, attendance, fees, notices, exams, transport, library, hostel, staff, timetable, homework, events, analytics, admission, certificates, parents, inventory, settings and reports are all fully built screens, every one routed in `app_router.dart`
- Teacher / Student / Parent dashboards and key flows
- Accountant, Librarian, Transport dashboards
- Firestore & Storage security rules
- Server-side push notifications (Cloud Functions trigger on new notices/homework/results) and server-verified Razorpay payments — see `functions/`
- Profile photo upload (Firebase Storage)
- QR-code attendance: teacher generates a short-lived scan-in code, student scans it, a Cloud Function verifies the session and the student's own class before writing the record — see `functions/src/attendance.ts`
- AI homework helper: student asks a question about a specific assignment and a Cloud Function proxies it to an LLM with assignment context and a guardrail against just handing over the final answer — see `functions/src/homeworkHelper.ts`
- CI/CD pipeline (`.github/workflows/flutter_ci.yml`): analyze/test + debug APK build run with zero setup; signed release build and automatic Firebase deploy are there too, gated behind secrets you add when ready — see [docs/CI_CD.md](docs/CI_CD.md)
- Demo mode (runs without Firebase configuration)

## Quick start

```bash
# Ensure Flutter is on PATH (this machine: C:\flutter\bin)
flutter pub get
flutter run
```

### Demo login

| Role | Email | Password |
|------|-------|----------|
| Admin | `admin@educonnect.demo` | `admin123` |
| Principal | `principal@educonnect.demo` | `principal123` |
| Teacher | `teacher@educonnect.demo` | `teacher123` |
| Student | `student@educonnect.demo` | `student123` |
| Parent | `parent@educonnect.demo` | `parent123` |
| Accountant | `accountant@educonnect.demo` | `accountant123` |
| Librarian | `librarian@educonnect.demo` | `librarian123` |
| Transport | `transport@educonnect.demo` | `transport123` |

Demo OTP: `123456`

Or tap a role chip on the login screen and use **Continue as …**.

## Architecture

```
lib/
  core/           # theme, router, constants, widgets, errors, utils, services
  domain/         # entities, repository contracts, use cases
  data/           # models, datasources, repository impls, mock data
  presentation/   # Riverpod providers, screens
  app.dart
  main.dart
functions/        # Cloud Functions: push notifications, payment verification,
                  # QR attendance verification, AI homework helper
```

- **Clean Architecture** boundaries between domain / data / presentation
- **Repository pattern** with demo + Firebase dual path (`AppConstants.useDemoMode`)
- **Riverpod** for auth, theme, locale
- **GoRouter** role-aware redirects

## Firebase setup

See [docs/SETUP.md](docs/SETUP.md) for local dev setup, and
[docs/FIREBASE_GO_LIVE.md](docs/FIREBASE_GO_LIVE.md) for the full
click-by-click guide to creating a real Firebase project, deploying
security rules, and bootstrapping the first admin account. Set
`AppConstants.useDemoMode = false` after configuring Firebase.

Security rules live in:

- `firebase/firestore.rules`
- `firebase/storage.rules`
- `firebase/firestore.indexes.json`

## Tech stack

| Layer | Technology |
|--------|------------|
| Mobile | Flutter 3.44+ |
| State | Riverpod |
| Routing | Go Router |
| Backend | Firebase Auth, Firestore, Storage, FCM, Analytics, Crashlytics |
| Local | Hive + SharedPreferences |
| UI | Material 3, Google Fonts, Shimmer, fl_chart |

## Roadmap (next phases)

1. ~~Wire every admin module to Firestore repositories~~ — done in code;
   needs a live Firebase project, see [docs/FIREBASE_GO_LIVE.md](docs/FIREBASE_GO_LIVE.md)
2. ~~Server-verified payments, server-triggered push notifications, profile
   photo upload~~ — done in code; needs your own Razorpay test/live keys,
   see [docs/FIREBASE_GO_LIVE.md §8](docs/FIREBASE_GO_LIVE.md)
3. ~~QR-code attendance~~ — done in code, needs the Cloud Functions deploy
   (same as everything else in `functions/`)
4. ~~AI homework assistant~~ — done in code; needs your own Anthropic API
   key, see [docs/FIREBASE_GO_LIVE.md §9](docs/FIREBASE_GO_LIVE.md)
5. ~~GitHub Actions CI/CD~~ — done; signed release build + auto-deploy are
   gated behind secrets, see [docs/CI_CD.md](docs/CI_CD.md)
6. Real fleet-GPS backend for live bus tracking (currently a client-side
   simulated stub — see FIREBASE_GO_LIVE.md §7), library barcode scanning
7. Face recognition attendance (deliberately out of scope for now — a
   biometric feature needs its own consent/privacy design pass)
8. Separate flavor apps (Admin / Teacher / Parent / Student)
9. OCR document scanner, Fastlane store publishing

## License

Private — all rights reserved.
