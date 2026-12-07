# CI/CD pipeline

`.github/workflows/flutter_ci.yml` runs on every push/PR to `main`. Three jobs
need **no configuration at all** and run immediately:

- **analyze_and_test** — `flutter analyze` + `flutter test`
- **build_android_debug** — builds an unsigned debug APK, uploaded as a
  workflow artifact you can download and install directly
- **functions_build** — `npm ci` + `tsc` over `functions/`, so a Cloud
  Functions type error fails CI the same way a Dart error does

Two more jobs exist but are **off by default** and skip themselves (no
error, just a greyed-out "skipped" job) until you turn them on:

## 1. Signed Android release build

Turn on by setting the repository variable `ANDROID_RELEASE_READY` to
`true` (**Settings → Secrets and variables → Actions → Variables**), then
add these **secrets** (same page, **Secrets** tab):

| Secret | How to get it |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Generate a release keystore once: `keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`, then `base64 -w0 upload-keystore.jks` (or on Windows, `certutil -encode upload-keystore.jks keystore.b64`) and paste the output |
| `ANDROID_KEYSTORE_PASSWORD` | The password you set when generating it above |
| `ANDROID_KEY_PASSWORD` | Usually the same as the keystore password unless you set a separate one |
| `ANDROID_KEY_ALIAS` | `upload` (or whatever `-alias` you used above) |

**Keep `upload-keystore.jks` somewhere safe outside git** — losing it means
you can never publish an update to an app already live on the Play Store
under that signing key.

## 2. Automatic Firebase deploy

Turn on by setting the repository variable `FIREBASE_DEPLOY_READY` to
`true`, then add the secret:

| Secret | How to get it |
|---|---|
| `FIREBASE_TOKEN` | Run `firebase login:ci` locally once (opens a browser to your Google account) and paste the token it prints |

Once on, every push to `main` automatically deploys
`firebase/firestore.rules`, `firebase/firestore.indexes.json`,
`firebase/storage.rules`, and `functions/` to your live project — the same
command from [FIREBASE_GO_LIVE.md §4](FIREBASE_GO_LIVE.md), just automatic
instead of something you run by hand.

## What this pipeline deliberately does NOT do

- **Publish to the Play Store / App Store automatically.** That needs a
  Play Console / App Store Connect account, their own API credentials, and
  a decision about staged rollout — set up Fastlane or the
  `r0adkll/upload-google-play` action yourself once you have a developer
  account; this pipeline only gets you as far as a signed, downloadable
  build.
- **Build iOS.** iOS builds need a macOS runner (`runs-on: macos-latest`)
  and your own Apple Developer signing certificate/provisioning profile —
  add a job mirroring `build_android_release` once you have those.
