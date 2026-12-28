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
Storage starts empty: there is no demo data and no predefined places.

Quick build:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\SafeMate-1.0.0.apk -Force
```
