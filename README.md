# Common-Template

This repository contains **CostFlow** — a Flutter app that helps you
"Make Smarter Career Moves." by comparing salaries, job offers and monthly
living costs across Indian cities.

- App source: [`Source-Code/`](Source-Code/) — see
  [`Source-Code/README.md`](Source-Code/README.md) for features, Firebase setup,
  testing and build instructions.
- Installable release APK: [`apk/CostFlow-release.apk`](apk/CostFlow-release.apk)
  — see [`apk/README.md`](apk/README.md) for install steps.
- Shared template/setup workflow files live under `.github/` and `setup/`.

Quick build:

```powershell
cd Source-Code
flutter pub get
flutter test
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\CostFlow-release.apk -Force
```
