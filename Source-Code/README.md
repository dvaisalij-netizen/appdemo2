# SafeMate

**Your safety companion.** SafeMate is a Flutter Android app for keeping a personal
list of safe public places — police booths, help desks and well-lit public places —
that you enter manually and store privately on your device.

## Features

- Animated SafeMate splash screen with a custom shield logo.
- Three-step onboarding with **Skip** and **Get Started** actions.
- Home dashboard with area search, emergency access, category tiles and recent places.
- Bottom navigation: **Home**, **Explore**, **Saved Places** and **Profile**.
- Categories: **Police Booth**, **Help Desk** and **Well-Lit Public Place**.
- Full manual CRUD for places: name, category, area/locality, full address,
  opening hours, optional coordinates and personal notes.
- Area-based search across place name, area, address and opening hours.
- Optional GPS location with an in-app permission explanation before the system prompt.
- Distance calculation and **Nearest first** sorting when location is available.
- External map navigation using saved coordinates (`geo:` intent with a Google Maps
  web fallback).
- Bookmark/save places and manage them from the Saved Places screen with search and
  delete options.
- One-tap **Call 112** from the dashboard, profile and emergency screen — always
  requires confirmation before opening the phone dialer.
- Emergency information screen with useful safety contacts and practical guidance.
- SQLite persistence for places, notes, bookmarks, onboarding preference and theme.
- Chrome/web preview support for quick demos, backed by local browser storage.
- Loading indicators, form validation, empty states and error handling.
- Material 3 light and dark themes using navy blue, purple, white and soft pink.
- **No demo data and no predefined places** — storage starts empty.

## Privacy

Everything is stored locally in SQLite on Android (and in `localStorage` in the
Chrome preview build) on the device. There are no accounts, no analytics and no
uploads. Location is optional and used only on-device to calculate distance to
places you saved.

## Dependencies

Kept intentionally small:

- `sqflite` + `path` — local SQLite database
- `geolocator` — optional GPS location and permission handling
- `url_launcher` — phone dialer and external map apps
- `web` — browser `localStorage` repository for the Chrome preview
- `material_ui` — official Flutter Material UI package

## Run and test

All commands run from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

To preview in Chrome:

```powershell
flutter run -d chrome --web-port=8080
```

## Build the release APK

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\SafeMate-1.0.0.apk -Force
```

Release builds currently use the Flutter debug signing config so the APK is directly
installable for testing. Configure a production keystore before publishing to a store.

## Android configuration

- Application ID / namespace: `com.safemate.app`
- App label: `SafeMate`
- Permissions: `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` (optional GPS) and
  `INTERNET` (Flutter debug tooling / map web fallback)
- Dialer and external map access are declared through Android `<queries>` intents;
  no `CALL_PHONE` permission is required because SafeMate opens the dialer instead of
  placing calls directly.

## Project layout

```text
lib/
  main.dart                       App entry, splash/onboarding routing, theme
  models/place.dart               SafePlace model and categories
  data/place_repository.dart      Persistence contract
  data/app_database.dart          SQLite implementation (places + settings)
  data/repository_factory.dart    Platform-selected repository factory
  data/web_place_repository.dart  Browser localStorage implementation
  services/location_service.dart  Geolocator permission and position wrapper
  services/launch_service.dart    url_launcher wrapper for dialer and maps
  state/app_controller.dart       App state, search, distance sorting, location flow
  theme/app_theme.dart            Navy/purple/soft-pink Material 3 themes
  utils/distance.dart             Haversine distance and formatting
  screens/                        Splash, onboarding, shell, home, explore, saved,
                                  profile, place form, place details, emergency
  widgets/                        Logo, shared controls, place card, dialogs/actions
test/
  app_controller_test.dart        CRUD, search, permissions, distance, intents
  widget_test.dart                Onboarding, navigation, CRUD UI, emergency,
                                  location flow, profile/theme and compact layout
web/
  index.html, manifest.json       Chrome preview shell (SafeMate branding)
../assets/screenshots/            Real app captures referenced by the changelog
```
