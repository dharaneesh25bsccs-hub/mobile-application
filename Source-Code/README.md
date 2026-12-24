# MindfulMinutes (Source-Code)

MindfulMinutes is a Flutter micro-meditation app for 1–3 minute sessions that fit into breaks, commutes, or work pauses.

## Features
- Pick a session by **duration (1, 2, or 3 minutes)** and **mood** (Calm, Focused, Stressed, Sleepy, Energized)
- Guided session timer with gentle breathing cue and completion tracking
- **Progress tracker**: total minutes, sessions, day streak, and recent session history
- **Gentle reminders**: add/toggle/delete user-chosen reminder times (stored locally)
- **Offline-first** local storage using `shared_preferences` (no login/backend)
- Material 3 UI with light + dark theme support

## Run
```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter test
flutter analyze
```

## Build Android
```powershell
cd Source-Code
flutter build apk --release
```

Release APK (generated in this workspace): `../apk/mindfulminutes-1.0.0.apk`
