# Going live on real Firebase (step-by-step)

The app's code already supports a real Firebase backend for every module —
every repository in `lib/data/repositories/` has both a demo-mode path and a
real Firestore path, switched by `AppConstants.useDemoMode`. What's missing is
the actual Firebase project. These steps have to be done by you (they need
your own Google login, which Claude cannot do on your behalf). Once done,
tell Claude and the final code wiring (flipping the flag, deploying rules)
can be finished for you.

## 1. Create the Firebase project

1. Go to <https://console.firebase.google.com/> and sign in with your Google
   account.
2. Click **Add project**. Name it (e.g. `educonnect-prod`). Accept defaults
   for Google Analytics (you can disable it, it's optional).
3. Wait for project creation to finish, then click **Continue**.

## 2. Enable the services the app uses

In the left sidebar of your new project:

1. **Build → Authentication** → **Get started**.
   - **Sign-in method** tab → enable **Email/Password**.
   - Also enable **Phone** (needed for OTP login). You may need to add a
     test phone number here while developing (Authentication → Sign-in
     method → Phone → Phone numbers for testing) so you're not charged for
     real SMS during development.
2. **Build → Firestore Database** → **Create database** → start in
   **Production mode** → pick a region close to your users (e.g.
   `asia-south1` for India) → **Enable**.
3. **Build → Storage** → **Get started** → **Production mode** → same
   region → **Done**.
4. **Build → Cloud Messaging** — no setup needed yet, it activates
   automatically once the app is configured below.
5. (Optional but recommended) **Analytics** and **Crashlytics** — enable
   from **Project settings → Integrations**, or they'll prompt you the first
   time the app tries to use them.
6. **Project settings (gear icon) → General** — note your **Project ID**,
   you'll want it handy.

## 3. Install the FlutterFire CLI and connect the app

Run these yourself in a terminal (Command Prompt) in `C:\MySchool-Pro2.0`,
since the login step opens a browser window for your Google account:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

- It will ask you to pick the Firebase project you just created.
- It will ask which platforms to configure — select **android**, **web**,
  and **ios** (per what you told me you want supported).
- This generates `lib/firebase_options.dart`, and platform config files
  (`android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`,
  and web config baked into `firebase_options.dart`).

**Tell me once this is done** — I'll then:
- Update `lib/main.dart` to pass `DefaultFirebaseOptions.currentPlatform`
  into `Firebase.initializeApp()`.
- Flip `AppConstants.useDemoMode` to `false`.
- Deploy the security rules and indexes (step 4 below) if you give me the
  Firebase CLI token, or you can run the one command yourself (also step 4).

## 4. Deploy security rules, indexes & Cloud Functions

Also from `C:\MySchool-Pro2.0` (requires `npm install -g firebase-tools` once,
then `firebase login`). Your Firebase project needs to be on the **Blaze
(pay-as-you-go)** plan for Cloud Functions to deploy at all — Firebase will
prompt you for this when you try; it has a generous free tier, and a small
school's traffic (a few thousand pushes/payments a month) will likely cost
nothing or close to it.

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

```bash
cd functions
npm install
cd ..
firebase deploy --only functions
```

This pushes `firebase/firestore.rules`, `firebase/firestore.indexes.json`,
`firebase/storage.rules`, and the `functions/` Cloud Functions (push
notifications + server-verified payments — see §8 below) — all already
written and ready to deploy as part of this session's changes.

## 5. Create the first Admin account (bootstrap)

There's no public sign-up screen (by design — schools shouldn't let anyone
self-register as admin). Create the very first account manually:

1. **Authentication → Users → Add user** — enter an email and password for
   yourself (e.g. `admin@yourschool.com`). Click **Add user** and copy the
   **User UID** it shows you.
2. **Firestore Database → Start collection** (if `users` doesn't exist yet)
   → Collection ID: `users` → **Document ID**: paste the UID you copied →
   add these fields exactly (match the types shown):

   | Field | Type | Value |
   |---|---|---|
   | `email` | string | the email you used above |
   | `displayName` | string | your name, e.g. `School Admin` |
   | `role` | string | `admin` |
   | `schoolId` | string | `school_001` (pick any id, just reuse it everywhere) |
   | `schoolName` | string | your school's name |
   | `isActive` | boolean | `true` |
   | `createdAt` | timestamp | now |

3. Also create a matching school document: collection `schools`, document
   ID `school_001` (same id you used above), with at least a `name` field.
4. Log into the app with that email/password once `useDemoMode = false` is
   set — you should land on the Admin dashboard, now backed by real data.
5. From the Admin dashboard, use the in-app screens (Students, Teachers,
   Classes, etc.) to create everyone else — no more manual Firestore editing
   needed after this one bootstrap step.

## 6. Native platform notes

- **Android**: `flutterfire configure` already drops
  `google-services.json` into `android/app/`. For phone-auth SMS
  auto-retrieval to work smoothly, add your debug keystore's SHA-1 and
  SHA-256 to the Firebase Android app (**Project settings → Your apps →
  SHA certificate fingerprints**). Get them with:
  ```bash
  keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
  ```
- **iOS**: open `ios/Runner.xcworkspace` in Xcode (needs a Mac), confirm
  `GoogleService-Info.plist` was added to the Runner target, and enable the
  **Push Notifications** + **Background Modes → Remote notifications**
  capabilities.
- **Web**: phone-auth on web shows an invisible reCAPTCHA automatically;
  no extra setup, but add your deployed domain under **Authentication →
  Settings → Authorized domains** before going live.

## 7. GPS (left as a clean stub this round)

Live bus GPS (`TransportRepositoryImpl.watchBusLocation`) has no real
backend yet — demo mode simulates movement with a client-side timer.
Wiring a real driver-app → Firestore → map pipeline is a separate, larger
piece of work; happy to scope it once you have GPS hardware/driver app
requirements decided.

## 8. Push notifications (server-side) & verified payments

Two things that used to be gaps are now real, but both need one-time
backend setup once you're on a live project:

### Push notifications

`functions/src/notifications.ts` sends a push automatically whenever a
notice, homework item, or published exam result is created — no extra
config needed beyond deploying `functions/` (step 4). The client
(`NotificationService.syncTokenForUser`) already saves each signed-in
device's FCM token onto its `users/{uid}` doc on login, which is how the
functions know where to send.

### Payments — Razorpay server verification

Before this session, the app trusted whatever the Razorpay Checkout SDK
told the *client* — no backend ever confirmed a payment actually happened,
which means a modified app build could have marked any fee "paid" for
free. `functions/src/payments.ts` fixes this with the standard
create-order → checkout → verify-signature flow Razorpay's own docs
describe. You need your own Razorpay key **and secret** (the secret never
ships in the app — only Cloud Functions ever see it):

1. Sign up at <https://dashboard.razorpay.com> (a free account is enough
   to get test-mode keys with no business verification needed yet).
2. **Settings → API Keys → Generate Test Key** — copy both the **Key Id**
   (starts `rzp_test_`) and **Key Secret**.
3. Set them as Cloud Functions secrets (prompts you to paste the value,
   keeps it out of your source tree and git history):
   ```bash
   firebase functions:secrets:set RAZORPAY_KEY_ID
   firebase functions:secrets:set RAZORPAY_KEY_SECRET
   ```
4. Redeploy functions so they pick up the secrets:
   ```bash
   firebase deploy --only functions
   ```
5. That's it — `academic_widgets.dart`'s fee payment button already calls
   `createRazorpayOrder` → opens Checkout → calls `verifyRazorpayPayment`
   automatically whenever `AppConstants.useDemoMode` is `false`; nothing
   else to wire up.
6. When you're ready for real money: generate **Live** keys instead (same
   two commands, same secret names) once Razorpay finishes your business
   KYC — the app code doesn't change either way.

### Profile photo upload

`lib/core/services/storage_service.dart` now actually uses the
`schools/{schoolId}/avatars/{userId}/` Storage path that
`firebase/storage.rules` already had rules for — "Change photo" in the
account menu (top-right avatar, every role) picks an image and uploads it.
Needs nothing beyond the Storage rules already being deployed (step 4).

## 9. QR-code attendance & the AI homework helper

### QR-code attendance

Needs nothing beyond `functions/` being deployed (step 4) — there's no
separate key or account to set up. The teacher's "Generate scan-in QR"
button (`lib/presentation/screens/teacher/attendance_qr_dialog.dart`)
writes a short-lived `attendance_sessions` doc directly (teachers can
already write attendance under `firebase/firestore.rules`); the student's
scan screen calls the `markAttendanceByQr` function
(`functions/src/attendance.ts`), which is what actually re-checks the
session is live, matches the student's own class, and writes the
`attendance` record — a direct client write there was never possible,
since `firestore.rules` only lets admins/teachers write that collection.

A code expires 10 minutes after the teacher generates it, or sooner if
they tap "Close session" — either way, the teacher just generates a fresh
one for the next period.

### AI homework helper

Student taps a homework item → "Ask for help" and the question goes to
`askHomeworkHelper` (`functions/src/homeworkHelper.ts`), which calls the
Anthropic API with the assignment's own title/description as context, and
an instruction to explain + give a similar worked example rather than
hand over the graded answer. You need your own Anthropic API key (the key
never ships in the app — only this Cloud Function ever sees it):

1. Create a key at <https://console.anthropic.com/settings/keys> (needs
   an Anthropic account with billing set up — usage is pay-as-you-go).
2. Set it as a Cloud Functions secret:
   ```bash
   firebase functions:secrets:set ANTHROPIC_API_KEY
   ```
3. Redeploy functions so they pick it up:
   ```bash
   firebase deploy --only functions
   ```
4. (Optional) The model is a plain config value, not a secret, so you can
   change it without touching code — set a Firebase config/params value
   for `ANTHROPIC_MODEL` if you'd rather default to a different Claude
   model than the one `homeworkHelper.ts` ships with.
5. Every question asked is logged (question + a short excerpt of the
   answer, not full homework content) to `homework_helper_logs`, readable
   by teachers/admins — not to police students, just so a teacher can see
   the tool is actually helping rather than being copy-pasted blind.
