# Common-Template — SafeMate

This repository contains **SafeMate** — a Flutter Android safety companion for
manually saving trustworthy public places and reaching emergency help quickly.

- App source: [`Source-Code/`](Source-Code/) — see
  [`Source-Code/README.md`](Source-Code/README.md) for features, testing and
  build instructions.
- Release APK: [`apk/SafeMate-1.0.0.apk`](apk/SafeMate-1.0.0.apk) — see
  [`apk/README.md`](apk/README.md) for install notes.
- Shared template/setup workflow files live under `.github/` and `setup/`.

SafeMate stores every place, personal note and bookmark in SQLite on the device.
Storage starts empty: there is no demo data and no predefined places. The same
app also runs as a Chrome/web preview, where the browser `localStorage` fallback
keeps everything on the local browser profile.

Quick build:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\SafeMate-1.0.0.apk -Force
```

Preview in Chrome:

```powershell
cd Source-Code
flutter run -d chrome --web-port=8080
```

## Screenshots

Real captures of the running app are stored in [`assets/screenshots/`](assets/screenshots/):

- `01-onboarding.png`
- `02-explore-places.png`
- `03-home-dashboard.png`
- `04-saved-places.png`
- `05-explore-nearby.png`
- `06-profile-dark.png`
