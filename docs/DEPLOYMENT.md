# Deployment Guide

## Environments

| Flavor | Demo mode | Firebase | Purpose |
|--------|-----------|----------|---------|
| development | true | optional | Local UI / QA |
| staging | false | staging project | Pre-prod |
| production | false | production project | Live schools |

Use `--dart-define=DEMO_MODE=true` in later phases to toggle without code edits.

## Android release checklist

1. Create upload keystore; configure `android/key.properties`.
2. Set applicationId `com.educonnect.edu_connect` (or your brand id).
3. `flutter build appbundle --release`
4. Upload to Play Console (internal track first).
5. Enable Play App Signing.

## iOS release checklist

1. Configure signing team in Xcode.
2. `flutter build ipa --release`
3. Upload via Transporter / Xcode Organizer.
4. Complete App Privacy questionnaire (student data = sensitive).

## Firebase production checklist

- [ ] App Check enabled
- [ ] Firestore rules deployed
- [ ] Storage rules deployed
- [ ] Backup schedule for Firestore
- [ ] Crashlytics alerts
- [ ] FCM server key / APNs configured
- [ ] Budget alerts on Blaze plan

## CI/CD (recommended)

GitHub Actions jobs:

1. `flutter analyze` + `flutter test`
2. Build APK / IPA on tags
3. Fastlane `supply` / `deliver` for store upload

Starter workflow path (add in Phase 2): `.github/workflows/ci.yml`
