# apk/

Release APKs are copied here after a build.

## CostFlow

- **APK:** `apk/CostFlow-release.apk`
- **Package:** `com.costflow.app`
- **Version:** 1.0.0 (build 1)

Build it from the repository root:

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\CostFlow-release.apk -Force
```

Install on a connected Android phone (USB debugging enabled) or emulator:

```powershell
adb install -r apk\CostFlow-release.apk
```

Or open the APK on the phone and allow installation from that source.

The app runs without any extra configuration in offline mode. To enable
Firebase Auth + Firestore, rebuild with the `--dart-define=FIREBASE_*` values
described in `Source-Code/README.md`.

Release builds currently use the Flutter debug signing config. Configure a
production keystore before publishing to a store.
