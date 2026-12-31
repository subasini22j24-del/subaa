# Staywise — Hotel Stay Organizer

Staywise keeps hotel reservations, dates, confirmation details, and personal notes together. Booking records are stored in a local SQLite database on the device.

## Requirements

- Flutter SDK compatible with Dart `^3.14.3`
- Android Studio or an Android device/emulator for running the SQLite-backed app

## Run

From this directory:

```powershell
flutter pub get
flutter test
flutter run
```

The welcome screen includes login and account-creation forms for the future authentication flow. No authentication provider is configured yet; choose **Explore as a guest** to use the organizer.

## Release APK

```powershell
flutter build apk --release
```

The APK is written under `build/app/outputs/flutter-apk/`. Build output is excluded from Git.
