# MindfulMinutes — Implementation Plan

## Goal (restated)
Build **MindfulMinutes**, a Flutter mobile app (also runnable on Chrome for review) that helps users build a consistent micro-meditation habit through **1–3 minute sessions** that fit into class breaks, commutes, or work pauses.

**Outcome (done looks like):** On opening the app, users can pick a session by **time (1–3 min)** and **mood**, complete a short guided/timed session, see **gentle reminders** configured for moments they choose, and view a **minutes-meditated tracker** that encourages consistency. The app works **offline-first** with no login.

## App identity
- **App name:** MindfulMinutes
- **Package / project name:** `mindful_minutes`
- **Org:** `com.example`
- **Platforms:** Android, Web (Chrome for screenshots/dev)

## Screens (one line each)
1. **Home / Session Picker** — Choose a 1–3 minute duration and a mood, then start a micro-meditation session.
2. **Session Player** — Calm countdown timer for the selected session with gentle breathing cue; complete or cancel and save progress.
3. **Progress / Tracker** — Shows total minutes meditated, session count, consistency streak, and recent session history.
4. **Reminders / Settings** — Lets users add/toggle/remove gentle reminder times they choose and manage simple app preferences.

## Bottom navigation items
- **Home** (session picker) — icon: `spa` / `self_improvement`
- **Progress** (tracker) — icon: `insights` / `bar_chart`
- **Reminders** (settings/reminders) — icon: `notifications_none`

## Data model & local persistence (offline-first)
No backend, no login. All data stored locally on device.

### Models
- `MeditationSession`
  - `id` (String)
  - `startedAt` (ISO8601 String / DateTime)
  - `durationMinutes` (int, 1–3)
  - `mood` (String: Calm, Focused, Stressed, Sleepy, Energized)
  - `completed` (bool)
- `ReminderSetting`
  - `id` (String)
  - `hour` (int, 0–23)
  - `minute` (int, 0–59)
  - `enabled` (bool)
  - `label` (String, e.g. "Class break")
- `AppStats` (derived, not persisted separately)
  - `totalMinutes` (int)
  - `totalSessions` (int)
  - `currentStreakDays` (int)
  - `lastMeditatedDate` (DateTime?)

### Persistence approach
- Use `shared_preferences` for lightweight offline-first local storage.
- Store sessions as a JSON-encoded list under a stable key (e.g. `mindful_sessions`).
- Store reminder settings as a JSON-encoded list under `mindful_reminders`.
- Store small preferences (theme mode preference if needed) as simple keys.
- Read on app start / screen init; write immediately on create/update/delete/complete.
- Stats are computed from persisted sessions via a small service (`StatsService`) to keep logic testable.

### Reminder behavior (honest scope)
- User-chosen reminder times are persisted and managed in-app (add/toggle/remove) with gentle messaging.
- In-app: show gentle reminder banners/prompts when the app is open around configured times.
- Android local notifications will be wired if Flutter/Android toolchain and plugin setup are available during implementation (`flutter_local_notifications` / timezone). Web/Chrome support is limited; this will be reported honestly.

## Theme
- **Material 3** (`useMaterial3: true`)
- **Light + dark** themes using `ColorScheme.fromSeed(seedColor: ...)` with a calm palette (sage/teal).
- Consistent rounded cards, spacious padding, calm typography.
- System theme mode supported (light/dark).

## Folder-by-folder file structure (`lib/`)
```
Source-Code/
  pubspec.yaml
  lib/
    main.dart                         # App entry point
    app.dart                          # MaterialApp, themeMode, bottom-nav shell
    theme/
      app_theme.dart                  # Material 3 light/dark ThemeData
    models/
      meditation_session.dart         # Session model + JSON
      reminder_setting.dart           # Reminder model + JSON
    services/
      storage_service.dart            # shared_preferences load/save
      stats_service.dart              # totals/streak/history calculations
      reminder_service.dart           # reminder scheduling/in-app checks (platform-aware)
    screens/
      home_screen.dart                # Duration + mood picker
      session_player_screen.dart      # Timer/countdown session UI
      progress_screen.dart            # Minutes tracker + history
      reminders_screen.dart           # Reminder CRUD/toggles
    widgets/
      duration_selector.dart          # 1/2/3 minute selector
      mood_chip.dart                  # Mood choice chips
      session_card.dart               # Recent session/history card
      stat_tile.dart                  # Progress metric tile
      gentle_reminder_banner.dart     # Gentle in-app reminder UI
    utils/
      constants.dart                  # Moods, durations, keys
      date_time_utils.dart            # Formatting/streak helpers
  test/
    models/
      meditation_session_test.dart    # Model serialization test
    services/
      stats_service_test.dart         # Stats/streak calculation test
    widget_test.dart                  # Basic app smoke test (updated)
  assets/
    screenshots/                      # Real Chrome screenshots (NN-short-name.png)
```

## Milestones (small, working, commit-ready increments)

| Milestone | What it delivers | Screenshot | Verification |
|---|---|---|---|
| M1 - Scaffold & shell | `flutter create` in `Source-Code` (if needed), base deps, Material 3 light/dark theme, bottom-nav app shell, placeholder screens, app runs on Chrome | `assets/screenshots/01-shell-home.png` | `flutter analyze` (0 errors), `flutter test` passes |
| M2 - Picker & data model | Add session/reminder models, storage service, Home picker UI (1/3 min + mood chips) with selected state and "Start session" flow | `assets/screenshots/02-session-picker.png` | `flutter analyze`, `flutter test` (model/storage tests) |
| M3 - Session player | Session player screen with countdown timer, calm visual/breath cue, complete/cancel actions; completed sessions persisted locally | `assets/screenshots/03-session-player.png` | `flutter analyze`, `flutter test` |
| M4 - Progress tracker | Progress screen reads persisted sessions and shows total minutes, session count, streak, recent history; empty state | `assets/screenshots/04-progress-tracker.png` | `flutter analyze`, `flutter test` (stats tests) |
| M5 - Reminders | Reminders screen to add/toggle/delete user-chosen reminder times; persisted locally; gentle reminder messaging/service wiring (platform-aware) | `assets/screenshots/05-reminders.png` | `flutter analyze`, `flutter test` |
| M6 - Polish & release | Dark-mode/empty-state/accessibility polish, final tests, README notes as needed, release APK/AAB built and copied to `apk/` (not committed unless asked) | `assets/screenshots/06-dark-mode-final.png` | `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release` |

## Screenshot plan
- Run app with: `flutter run -d chrome --web-port=8080`
- Keep Chrome focused/maximized.
- Capture one real screenshot per milestone using the required PowerShell capture command.
- Save in order to `assets/screenshots/01-shell-home.png` ... `06-dark-mode-final.png`.
- Reference the screenshot file in that checkpoint's changelog entry.
- If capture fails, write "screenshot not captured" (never fabricate/reuse).

## Verification at each milestone
From `Source-Code/`:
1. `flutter analyze` — must report 0 errors (paste real output).
2. `flutter test` — must pass (paste real output).
3. Run app on Chrome and capture real screenshot for the milestone.
4. Commit checkpoint (only after user replies): primary commit + separate `docs(changelog): record progression for <hash>` commit, then push both.

## Risks / open questions
- **Flutter SDK missing on this machine right now** (`flutter` not recognized). Steps 3–6 require Flutter installed/on PATH; I will report real output and cannot fabricate results.
- **Android toolchain/ADB not confirmed** (ADB missing). Chrome is the planned screenshot target; Android build may require additional SDK setup.
- **Local notifications across platforms:** true scheduled notifications on Android require plugin + platform setup; web/Chrome support is limited. Reminder times will be persisted and usable in-app; platform notification capability will be implemented/reporting honestly based on available toolchain.
- **Template gitlink:** root repo tracks `Common-Template` as a gitlink; template wiring was copied to root for the working project without modifying the gitlink.
- **Commit count target:** >=20 commits total by end of Step 5 (2 commits per checkpoint). I will split milestones into small real increments where sensible; I will not pad with empty/no-op commits.

## Commit/safety rules (applied throughout)
- Ask before overwriting existing files.
- Never stage/commit/push without explicit user reply.
- Every commit via commit agent flow: primary commit + separate changelog progression commit, then push both.
- Never commit secrets or `android/local.properties`. Never force-push.
- No fake test results, screenshots, or keylogger logs.
