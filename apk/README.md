# SafeMate Release APK

Install the release build on an Android device with:

```powershell
adb install -r apk\SafeMate-1.0.0.apk
```

- App name: **SafeMate**
- Package ID: `com.safemate.app`
- Version: `1.0.0` (version code `1`)
- Signing: debug signing configuration for direct testing

The APK is built from `Source-Code/` with:

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\SafeMate-1.0.0.apk -Force
```

App screenshots captured from the running SafeMate UI are available in
[`../assets/screenshots/`](../assets/screenshots/) and are referenced from the
changelog progression entries.
