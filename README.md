# KidIQ 🧠⚡

A Duolingo-style **brain-training game app for kids aged 6–12**, built with Flutter.
Kids climb a winding lesson path through 5 themed worlds, playing 12 unique
mini-games that train Logic, Memory, Focus, and Math — earning XP, gems,
streaks, badges, and cosmetics for their owl mascot along the way.

## ✨ Features

- **120 levels** across 5 worlds (Brain Base → Puzzle Forest → Memory Ocean → Sky Circuit → Genius Galaxy) with rising difficulty and **boss challenges** (double XP)
- **12 brain-training games**, 3 per skill:
  - **Logic**: Pattern Power, Shape Sudoku (matrix reasoning), Rule Finder
  - **Memory**: Memory Matrix, Simon Sequence, What Changed?
  - **Focus**: Odd One Out, Number Hunt (Schulte table), Stroop Tap
  - **Math**: Math Sprint, Balance Scale, Quick Compare
- **Reward engine**: XP, gems, hearts, daily streaks with freeze items, surprise chests, daily login chest, streak milestone bonuses, **36 tiered badges**, daily quests with animated reward chests
- **Sound design**: synthesized chiptune effects — combo dings that rise in pitch, chest sparkles, fanfares (see `tool/gen_sounds.dart`)
- **Profile**: per-skill levels, weekly XP chart, **Brain Score** (the visible "IQ improvement" metric), 8 avatars
- **Shop**: gem-only cosmetics the mascot actually wears — no real-money purchases
- **Parent gate** (math problem) protecting settings, external links, and the parent dashboard (weekly play time + skill progress)
- Daily reminder notifications, sound/haptics toggles, adjustable daily goal
- 100% offline — all progress stored locally with Hive, no account needed

## 🛠 Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter 3.x (Material 3, null safety) |
| State management | Riverpod |
| Navigation | go_router (splash → onboarding → tab shell, games full-screen) |
| Local storage | Hive (progress, streaks, settings — no backend) |
| Extras | audioplayers, confetti, fl_chart, flutter_local_notifications |

```
lib/
├── app/            # go_router config + tab shell
├── core/           # theme, sounds, haptics, reusable widgets (DuoButton, LessonNode, …)
├── features/       # home, games (12 + boss), quests, profile, shop, settings, onboarding
├── models/         # progress, lesson path/worlds, badges, quests, shop items
└── services/       # Hive repositories, session service, notifications
```

## 🚀 Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.24+ (`flutter doctor` should be green)
- Android SDK + a device with USB debugging enabled, or an emulator
- JDK 17+ (x64) for Gradle — if `JAVA_HOME` points elsewhere, run
  `flutter config --jdk-dir="<path-to-jdk>"`

> **Windows note:** if your project path contains non-ASCII characters
> (e.g. OneDrive's localized `ドキュメント`/`Documents` folder), Gradle will fail.
> Create an ASCII alias and build from there:
> `New-Item -ItemType Junction -Path C:\dev\kidiq -Target "<real path>"`

### Run

```bash
git clone https://github.com/meris01/kidiq.git
cd kidiq
flutter pub get
flutter run          # picks your connected device/emulator
```

### Build a release APK

```bash
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

Install on any Android phone with `adb install app-release.apk`, or just copy
the APK to the phone and open it (allow "install from unknown sources").

### Regenerate assets (optional)

```bash
dart tool/gen_sounds.dart            # re-synthesize the sound effects
dart run flutter_launcher_icons     # regenerate the launcher icon
```

## 🎮 First launch

The owl asks the kid's name, then drops them on the World 1 path with demo
progress seeded. Tap the bouncing node to play; finishing a session awards XP,
advances the path, and fills the daily quests. Settings live behind the
parent gate on the Profile tab (a grown-up solves a multiplication problem).

To reset everything: Settings → *Reset all progress*.

## 📄 License

Personal project — all rights reserved.
