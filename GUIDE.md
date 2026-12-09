# Dhofar Services: step-by-step guide

A small citizen services app for Dhofar Municipality, built with **Flutter + Firebase**.
Citizens log in, report a problem (pothole, broken light, waste, water leak) with a photo
and GPS location, and follow its status live. Staff change the status, and the citizen gets
a push notification. There is also a prayer-times screen for Salalah that calls a public REST API.

Every item in the job description is covered:

| Job description asks for | Where it is in this app |
|---|---|
| Dart / Flutter, Android + iOS | Whole project (`lib/`) |
| Authentication | Firebase Auth email login, register, reset password (`auth_service.dart`) |
| Firebase | Auth, Firestore, Storage, Cloud Messaging, Cloud Functions, App Check |
| REST APIs + JSON | Prayer times from Aladhan API (`prayer_api_service.dart`, `prayer_times.dart`) |
| Push notifications | FCM + Cloud Function (`notification_service.dart`, `functions/index.js`) |
| State management | Provider (`lib/providers/`) |
| Application security | `firestore.rules`, `storage.rules`, validation, App Check, error mapping |
| UI/UX | Material 3, Arabic + English with RTL, loading and error states |
| Testing | Unit tests with a mock HTTP client (`test/`) |
| Documentation / handover | This guide + comments in every file |

---

## Part 1: Setup (about 45 minutes)

### Step 0. Tools
1. Install **Flutter** (latest stable, 3.44 or newer) and **Android Studio** with the Flutter and Dart plugins.
   If Flutter is already installed, run `flutter upgrade`. Check with `flutter doctor`.
2. Install **Node.js 22 LTS** (needed for the Firebase CLI and the Cloud Function).
3. In a terminal:
   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```
   If `flutterfire` is "not found", add the pub cache to your PATH
   (Windows: `%LOCALAPPDATA%\Pub\Cache\bin`, Mac/Linux: `$HOME/.pub-cache/bin`).

### Step 1. Open the project
1. Unzip `dhofar_services.zip`.
2. Android Studio → **Open** → choose the `dhofar_services` folder.
3. In the Android Studio terminal: `flutter pub get`.

### Step 2. Create the Firebase project (in the browser)
1. Go to <https://console.firebase.google.com> → **Add project** → name it `dhofar-services`.
2. **Authentication** → Get started → **Email/Password** → Enable.
3. **Firestore Database** → Create database → **Production mode** → location **nam5 (United States)**.
   (The Cloud Function is set to `us-central1`, which matches nam5. If you pick another location,
   change `region` in `functions/index.js` to the same region.)
4. **Upgrade to Blaze plan** (pay-as-you-go; bottom-left "Upgrade"). This is required for
   **Storage** (photos) and **Cloud Functions** (notifications). A demo like this stays inside the
   free quota, but Google needs a card. Set a budget alert of 1 USD to be safe.
   *No card? Skip steps 5 and Part 3. Everything else works; just don't attach a photo.*
5. **Storage** → Get started → Production mode.

### Step 3. Connect the app to Firebase
In the Android Studio terminal, inside the project folder:
```bash
flutterfire configure --project=<your-project-id>
```
Choose **android** and **ios**. This overwrites `lib/firebase_options.dart` and creates
`android/app/google-services.json`. Those values identify your project; they are not secret
passwords. The real protection is the security rules (Step 4).

### Step 4. Deploy the security rules
```bash
firebase use --add            # pick your project
firebase deploy --only firestore:rules,storage
```

### Step 5. Run the app
Start an emulator (Device Manager) or plug in a phone with USB debugging, then press ▶ Run,
or `flutter run`.

1. Create an account and log in.
2. Tap **New report**, fill in the form, add a photo and location, submit.
3. Your report appears in **My reports** with status **New**.

### Step 6. Make yourself an admin
1. Firebase console → Authentication → copy your **User UID**.
2. Firestore → **Start collection** `admins` → Document ID = your UID → add any field,
   e.g. `name: "Staff"` → Save.
3. Log out and log in again. An **Admin** tab appears. Change a status with the ⋮ menu and
   watch **My reports** update instantly (real-time Firestore).

### Step 7. Push notifications (Cloud Function, Blaze plan)
```bash
cd functions
npm install
cd ..
firebase deploy --only functions
```
Now change a report status from the Admin tab (or directly in the Firestore console).
* App **closed or in background** → a system notification appears.
* App **open** → a SnackBar appears at the bottom.

Test notifications on a real phone or an emulator image **with Google Play**.
To debug: `firebase functions:log`.

### Step 8. App Check (optional, last)
App Check is already activated in `main.dart`. To enforce it:
1. Firebase console → **App Check** → register the Android app with **Play Integrity**.
2. Run the app in debug, find the line `Enter this debug secret into the allow list...` in the
   Run console, and add that token under App Check → Apps → ⋮ → **Manage debug tokens**.
3. Only then press **Enforce** for Firestore and Storage. (If you enforce before adding the debug
   token, the app will get permission errors.)

### Common problems
| Problem | Fix |
|---|---|
| `firebase_options.dart is a placeholder` | You did not run `flutterfire configure` (Step 3) |
| `PERMISSION_DENIED` in the console | Rules not deployed (Step 4), or App Check enforced without a debug token |
| Admin tab missing | Document ID in `admins` must equal your UID exactly; log out and in again |
| Location fails on emulator | Emulator ⋯ → Location → set a point → "Set location" |
| Gradle minSdk error | In `android/app/build.gradle.kts` set `minSdk = 23` |
| No notifications | Blaze + function deployed? Allowed notifications? Emulator image has Google Play? |
| `flutter analyze` shows `material.dart is deprecated` (info) | Harmless on Flutter 3.47+. The code uses `package:flutter/material.dart` so it also builds on older 3.44+ |

---

## Part 2: How the code is organised

```
lib/
├── main.dart                 # Start: Firebase init, App Check, FCM, MultiProvider
├── app.dart                  # MaterialApp, themes, Arabic/English, AuthGate
├── firebase_options.dart     # Generated by flutterfire configure
├── core/
│   ├── constants.dart        # Collection names, categories, limits, API URL
│   ├── validators.dart       # Email / password / description validation
│   ├── app_strings.dart      # Arabic + English text, context.tr('key')
│   └── app_exception.dart    # One error type with a translation key
├── models/
│   ├── report.dart           # Report + ReportStatus enum, fromFirestore
│   └── prayer_times.dart     # fromJson for the REST API
├── services/                 # Talk to the outside world (no UI)
│   ├── auth_service.dart
│   ├── report_service.dart
│   ├── storage_service.dart
│   ├── location_service.dart
│   ├── notification_service.dart
│   └── prayer_api_service.dart
├── providers/                # State (ChangeNotifier)
│   ├── auth_provider.dart
│   ├── locale_provider.dart
│   └── prayer_times_provider.dart
├── screens/                  # UI
│   ├── auth/login_screen.dart
│   ├── home_screen.dart
│   ├── reports/new_report_screen.dart
│   ├── reports/my_reports_screen.dart
│   ├── prayer/prayer_times_screen.dart
│   └── admin/admin_reports_screen.dart
└── widgets/                  # Reusable UI pieces
    ├── report_tile.dart
    └── status_chip.dart
firestore.rules  storage.rules  functions/index.js  test/
```

**The layers, in one sentence each (say this in the interview):**
* **Screens** only draw UI and react to user taps.
* **Providers** hold state and call `notifyListeners()` so screens rebuild.
* **Services** talk to Firebase, GPS and HTTP, and turn low-level errors into `AppException`.
* **Models** convert raw data (Firestore maps, JSON) into typed Dart objects.

This is *separation of concerns*: I can replace Firebase with the Municipality's own REST
backend by changing only the services, without touching screens.

### Data model (Firestore)
```
users/{uid}        { email, createdAt, fcmTokens: [..] }
admins/{uid}       { name }                       ← created by hand, never from the app
reports/{autoId}   { userId, userEmail, category, description, photoUrl,
                     latitude, longitude, status: new|in_progress|done,
                     createdAt, updatedAt }
```
Storage: `reports/{uid}/{timestamp}.jpg`

---

## Part 3: Each feature explained

### 1. Login / register (Firebase Auth + Provider)
* `AuthProvider` listens to `authStateChanges()`. Firebase stores the session securely, so a
  returning user is logged in automatically.
* `AuthGate` in `app.dart` watches the provider: user is null → LoginScreen, else HomeScreen.
  No manual navigation after login.
* Errors are mapped to friendly messages. Wrong password and unknown email show the **same**
  message so an attacker cannot learn which emails are registered (user enumeration).
* Password rule: 8+ characters with letters and numbers (also turn on the password policy in
  Authentication → Settings for server-side enforcement).

### 2. Report an issue
Order on submit: validate the form → upload the photo to Storage → get its URL → save the
document in Firestore.
* `image_picker` with `imageQuality: 70, maxWidth: 1280` compresses photos (faster, cheaper).
* `geolocator` checks location services and permission before reading GPS.
* `FieldValue.serverTimestamp()` uses Google's clock, not the phone's (which can be wrong).
* `status` always starts as `new`; the rules reject anything else.

### 3. My reports with live status
`ReportService.myReports(uid)` returns a **Stream** from `.snapshots()`. `StreamBuilder`
rebuilds whenever Firestore pushes a change, so a status changed by staff appears in
under a second with no refresh. The stream is created once in `initState`, not in `build`,
to avoid opening a new listener on every rebuild.

### 4. Push notifications (FCM)
1. On login the app asks permission and calls `register()`; `onRegistered` gives the token.
2. Token saved in `users/{uid}.fcmTokens` with `arrayUnion` (supports several devices).
3. Cloud Function `notifyStatusChange` runs on every report update, checks the status really
   changed, reads the owner's tokens and sends with the Admin SDK. Invalid tokens are cleaned up.
4. On logout the token is removed so the next person on the phone gets no notifications for
   the previous user.

*Why a Cloud Function and not send from the app?* Sending FCM messages needs a server key. A key
inside the APK can be extracted, and anyone could spam all users. The server is the only safe place.

### 5. REST API (prayer times)
`GET https://api.aladhan.com/v1/timingsByCity?city=Salalah&country=Oman&method=8`
* `http` package with a 10-second **timeout**.
* Check `statusCode == 200`, then `jsonDecode` and `PrayerTimes.fromJson`.
* `SocketException` / `TimeoutException` → "No internet"; bad JSON → "Server error".
* `PrayerTimesProvider` has the classic **loading / error / data** states, with Retry and pull-to-refresh.
* The service accepts an `http.Client` in its constructor (**dependency injection**), so tests use
  a `MockClient` without internet: run `flutter test`.

### 6. Arabic + English
`LocaleProvider` holds the language; `context.tr('key')` reads from a map in `app_strings.dart`.
Setting `locale` on `MaterialApp` with the `flutter_localizations` delegates flips the whole
layout to **RTL** for Arabic automatically. For a large app I would switch to `gen-l10n` with `.arb` files.

---

## Part 4: Security (be ready to talk about this)

1. **Security rules are the real security.** The app can be decompiled; rules run on Google's
   servers on every request.
   * A citizen can only read reports where `userId == their uid`.
   * On create, the rules re-check everything: owner is the caller, category in the allowed list,
     description 10–500 chars, `status == 'new'`, only known fields, server timestamps.
   * Only admins may update, and only `status` and `updatedAt` (`diff().affectedKeys()`).
   * Nobody can delete reports (audit trail). Nobody can write `admins` from the app.
   * Storage: only into your own folder, only images, under 5 MB, no overwrite.
2. **Validate twice:** client validation for good UX, rules validation for security.
3. **Least privilege for staff:** the Admin tab is hidden for normal users, but hiding UI is
   not security. The rules block non-admins even if they modify the app.
4. **App Check:** proves requests come from the genuine app (Play Integrity / App Attest), which
   blocks scripts that copied the Firebase config.
5. **No secrets in the app.** Server keys and the Admin SDK live only in Cloud Functions.
6. **HTTPS only** for every network call.
7. **Error handling** never shows raw exceptions (which can leak internals) to users.
8. **Logout clears the FCM token** from the profile.
9. Release builds: obfuscate with
   `flutter build appbundle --obfuscate --split-debug-info=build/symbols`, sign with your own
   keystore (never commit it), and use `flutter_secure_storage` if you ever store tokens locally.

---

## Part 5: Interview cheat sheet

**"Explain the architecture."** Layered: screens → providers → services → Firebase/APIs, with
models in between. Provider for state because it is simple, official-recommended for small and
medium apps, and easy to test. For bigger apps I'd consider Riverpod or Bloc.

**"StatelessWidget vs StatefulWidget?"** Stateless has no internal changing data; Stateful has a
`State` object with `setState()`, `initState()` and `dispose()` (e.g. the forms that own
`TextEditingController`s, which I dispose to avoid leaks).

**"Future vs Stream?"** A Future gives one value later (login, HTTP call). A Stream gives many
values over time (auth state, live Firestore list).

**"What does `async`/`await` do?"** Lets the UI thread keep running while waiting for I/O;
`await` pauses only that function.

**"Why check `mounted`?"** After an `await`, the user may have left the screen; using its
`context` then would crash.

**"How do push notifications work?"** Token → saved per user → server (Cloud Function) sends via
FCM → OS shows it in background; `onMessage` handles foreground.

**"How do you secure Firebase?"** See Part 4. Key sentence: *"The client is never trusted; every
rule is enforced server-side."*

**"How would you integrate the Municipality's existing systems?"** Same pattern as the prayer
API: a service class per system, typed models with `fromJson`, timeouts, error mapping, auth
headers (e.g. a bearer token from login), and pagination.

**"How do you publish?"** Bump `version` in `pubspec.yaml`, `flutter build appbundle` (Android)
and upload to Google Play Console (internal → closed → production tracks);
`flutter build ipa` and upload with Xcode/Transporter to App Store Connect → TestFlight → review.

**"Testing and CI/CD?"** Unit tests (validators, API parsing with mocks), widget tests, and the
Firebase Emulator Suite for rules. In CI (GitHub Actions): `flutter analyze`, `flutter test`,
build, then deploy to Play internal track with Fastlane.

**"Performance?"** Compressed images, `const` widgets, `ListView.builder` (lazy), `IndexedStack`
to keep tabs alive, `limit(100)` on queries (pagination for real data), one stream per screen.

**"What would you add next?"** Pagination, offline support (Firestore caches by default),
a map view of reports, staff comments on reports, crash reporting with Crashlytics, analytics,
and role management with Firebase custom claims instead of the `admins` collection.

---

### Commands summary
```bash
flutter pub get
flutterfire configure --project=<id>
firebase deploy --only firestore:rules,storage
(cd functions && npm install) && firebase deploy --only functions
flutter run
flutter test
flutter analyze
flutter build appbundle --release
```
