# CostFlow

**Make Smarter Career Moves.** CostFlow is a Flutter app for comparing job
offers, salaries and monthly living costs across Indian cities so you can see
where your take-home pay goes furthest.

## Features

- **Onboarding & authentication** – sign up, sign in, password reset and change
  password. Firebase Authentication + Cloud Firestore are used automatically
  when Firebase is configured; otherwise the app runs fully offline with
  device-only accounts (salted SHA-256 password hashes) and local storage.
- **Salary & offers** – monthly gross, tax %, PF %, other deductions, automatic
  monthly/annual take-home, and saved job offers compared side by side.
- **City expense profiles** – full CRUD with six categories (accommodation,
  food, transportation, electricity, internet, entertainment). Six sample Indian
  city templates (Bangalore, Chennai, Coimbatore, Hyderabad, Pune, Mumbai) are
  included as clearly labelled estimates.
- **Comparisons** – compare any selected cities against your current salary or
  any saved offer, with savings/month, savings %, annual savings, best city,
  pie/bar charts and saved comparison history.
- **Reports & PDF** – export a professional PDF report (saved to app documents
  and shared via the system share sheet) and view/copy the summary.
- **Smart insights** – automatic category share, savings-rate and offer
  recommendations based on your numbers.
- **English & Tamil** UI with persistent dark/light theme.
- **Responsive layout** for phones and tablets with Material 3 design.

## Run & test

All commands run from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run                     # Android device / emulator
flutter run -d chrome --web-port=8080
```

## Build the release APK

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\CostFlow-release.apk -Force
```

The ready-to-install APK lives at `apk/CostFlow-release.apk` in the repository
root. Install it with:

```powershell
adb install -r apk\CostFlow-release.apk
```

Release builds currently use the Flutter debug signing config so the APK can be
installed directly for testing. Configure a production keystore before
publishing to a store.

## Firebase configuration (optional)

The app works out of the box in offline mode. To enable Firebase Auth +
Firestore sync, pass your Firebase Android app values at build time:

```powershell
flutter build apk --release `
  --dart-define=FIREBASE_API_KEY=... `
  --dart-define=FIREBASE_APP_ID=... `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... `
  --dart-define=FIREBASE_PROJECT_ID=... `
  --dart-define=FIREBASE_STORAGE_BUCKET=... `
  --dart-define=FIREBASE_AUTH_DOMAIN=...
```

Enable **Email/Password** in Firebase Authentication and deploy
`Source-Code/firestore.rules` so each user can only read/write their own
`users/{uid}` and `users/{uid}/appData/main` documents. No
`google-services.json` is required with this setup.

## Project layout

```
lib/
  main.dart                 App entry, routing, theme/locale wiring
  firebase_options.dart     Firebase options from --dart-define
  models/                   Salary, offers, cities, comparisons, sample cities
  services/                 Backend interface, Firebase + offline backends, PDF
  state/app_controller.dart App state, auth, persistence, calculations
  screens/                  Splash, onboarding, auth, dashboard, salary, cities,
                            compare, history, insights, reports, profile, shell
  l10n/app_strings.dart     English & Tamil strings
  theme/app_theme.dart      Light/dark Material 3 themes
  utils/                    Formatters, insight engine
  widgets/                  Shared widgets and fl_chart charts
assets/images/logo.png      CostFlow logo / launcher icon source
```
