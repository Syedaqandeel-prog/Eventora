# Eventora – Plan, Organize & Celebrate

A Flutter (Material 3) event planning app: events, budget & expenses, venue, menu, guests & RSVPs,
checklist, profile & settings. Dark purple design based on the supplied reference UI.

> **Verification status (please read):** this project was written in an environment with **no Flutter/Dart SDK
> and no access to pub.dev**, so `flutter pub get`, `flutter analyze`, `flutter test` and the APK build were
> **not run**. Only scripted checks were done (all imports resolve, all asset paths exist, brackets balance,
> every screen class is defined). Please run the steps below on your machine; if `flutter analyze` reports
> anything, it will most likely be a small fix.

## Requirements
- Flutter stable **3.35 or newer** (Dart 3.6+) – the code uses `withValues`, `initialValue` on dropdowns and
  `activeThumbColor`, which need a recent SDK.
- Android Studio / Android SDK, or a connected Android device.

## Setup & run
```bash
cd Eventora_Complete_Flutter_Project   # (the extracted folder)

# 1. Generate the Android platform folder (this ZIP ships lib/, assets/, pubspec.yaml; it does not
#    include a generated android/ folder because it could not be generated without the Flutter SDK).
#    It will NOT overwrite lib/ or pubspec.yaml.
flutter create --platforms=android --org com.eventora --project-name eventora .

# 2. Install packages
flutter pub get

# 3. Check the code
flutter analyze
flutter test

# 4. Run on a device / emulator
flutter run

# 5. Build a release APK
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk
```
Optional – set the launcher icon from `assets/icons/app_icon.png`:
```bash
dart run flutter_launcher_icons
```
Optional – set the app label: in `android/app/src/main/AndroidManifest.xml` change `android:label` to `Eventora`.

## The 10 screens
| # | Screen | File |
|---|--------|------|
| 1 | Splash (animated loader → onboarding) | `screens/splash_screen.dart` |
| 2 | Onboarding (3 pages, indicators, Skip/Next) | `screens/onboarding_screen.dart` |
| 3 | Sign Up / Login | `screens/auth_screen.dart` |
| 4 | Home Dashboard (+ bottom nav in `main_shell.dart`) | `screens/home_screen.dart` |
| 5 | Create Event (also used to edit) | `screens/create_event_screen.dart` |
| 6 | Event Details | `screens/event_details_screen.dart` |
| 7 | Budget Management | `screens/budget_screen.dart` |
| 8 | Guest Management | `screens/guests_screen.dart` |
| 9 | Event Checklist | `screens/checklist_screen.dart` |
| 10 | Profile & Settings | `screens/profile_screen.dart`, `settings_screen.dart` |

Supporting screens opened from the sections: Venue Details, Menu Plan, My Events, Notifications,
Help & Support, About.

## What works
- Create / edit / delete events (optional cover photo from gallery; otherwise a themed bundled image).
- Budget: add / edit / delete expenses by category; total, spent, remaining and the circular % update instantly.
- Guests: add / edit / delete, search, filter by RSVP, tap the status chip to change Confirmed / Pending / Declined.
- Checklist: 6 default tasks per new event; tick, add, edit, swipe-to-delete; progress updates automatically.
- Venue details and Menu plan (by course) per event.
- Profile: name, email, photo (all editable and shown dynamically); log out.
- Notifications screen: **in-app reminders generated from your data** (event date, pending RSVPs, open tasks,
  budget). These are not OS push notifications.
- **All data persists** on the device (SharedPreferences, JSON).

## Authentication & Firebase – honest status
- **Firebase is NOT configured or included**, so no cloud sync and no Firebase Auth is happening.
- Sign Up / Login use a **local on-device account** (`services/auth_service.dart`, password stored salted + SHA-256).
  It is meant as a working fallback, not production security. One account per device.
- The **Google / Apple buttons are UI only**; tapping them shows a message that sign-in isn't configured.

### Enabling Firebase later
1. Create a Firebase project, add an Android app with package name `com.eventora.eventora`
   (or whatever you passed to `--org`), and enable *Email/Password*, *Google* and a Firestore database.
2. Install the tools and generate config: `dart pub global activate flutterfire_cli && flutterfire configure`
3. Add `firebase_core`, `firebase_auth`, `cloud_firestore` (and `google_sign_in`) to `pubspec.yaml`,
   call `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` in `main()`.
4. Replace the internals of `AuthService` with `FirebaseAuth` calls, and implement the persistence in
   `StorageService`/`EventProvider` against Firestore (the models already have `toJson`/`fromJson`).

## Project structure
```
lib/
  main.dart
  constants/   colours, asset paths, event types
  models/      EventModel, Expense, Guest, ChecklistTask, MenuItem, UserProfile
  services/    StorageService (SharedPreferences), AuthService (local), ImageService
  providers/   AuthProvider, EventProvider (Provider / ChangeNotifier)
  screens/     all screens
  widgets/     reusable UI (buttons, fields, cards, images)
  utils/       theme, formatters, validators, reminders, navigation
assets/
  images/      logo, splash, onboarding (3), event covers (6), default avatar
  icons/       logo_icon.png, app_icon.png
test/          model/budget unit tests
```

## Assets
All images were **generated programmatically** (purple wedding mandap, birthday, corporate, conference, party,
generic) so there are no licensing concerns. They are illustrations, not photographs. To use real photos,
replace the files in `assets/images/` keeping the same filenames. There is no `assets/fonts/` folder – the app uses
the default Material font.

## Notes / limitations
- Currency is displayed as `Rs.` (as in the reference design).
- Portrait orientation only.
- Social sign-in, cloud sync and push notifications are not implemented (see above).
