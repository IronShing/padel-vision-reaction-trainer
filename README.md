# Padel Vision & Reaction Trainer

A Flutter Android app that guides you through professional vision drills designed for padel and racket sports — eye tracking, depth shifts, peripheral awareness, decisional speed, and balance-linked gaze stability.

## Features

- **5 Vision Drills**
  1. **Ball Tracking (Eyes Only)** — smooth pursuit for rally tracking
  2. **Near–Far Focus Switch** — accommodation and depth perception
  3. **Peripheral Awareness** — color / number cues for peripheral vision
  4. **Dynamic Choice (Ball Drops)** — decision speed and saccades
  5. **Balance + Visual Fixation** — vestibular balance + gaze stability
- **Session builder** — pick the drills you want
- **Per-drill timer** with ±5s adjust on the fly
- **Voice coach** — optional TTS cues (`flutter_tts`)
- **Fully offline** — no network, no analytics, no data leaves your device

## Build & Run

### Prerequisites
- Flutter SDK (Dart 3.11+)
- Android SDK / a connected Android device or emulator

### Run on a connected device
```bash
flutter pub get
flutter run
```

### Build a release APK
```bash
flutter build apk --release
```
The APK lands at `build/app/outputs/flutter-apk/app-release.apk`.

## Project Layout

```
lib/
  main.dart            # App entry / theme
  home_screen.dart     # Builder + session UI, timer logic
  drills.dart          # Drill model + catalog (5 drills)
  drill_visuals.dart   # CustomPaint visualizations per drill
  voice_coach.dart     # flutter_tts wrapper
```

## Usage

1. **Select Drills** — toggle the ones you want in your session
2. **Start** — runs each drill in order with a 1-second tick
3. **±5s** — adjust the current drill duration mid-session
4. **Prev / Next** — skip manually
5. **Voice** — toggle TTS for spoken cues

## Credits

Built for Saheb · Works offline · No data leaves your device.

Originally a single-file React/Vite app; ported to Flutter.

## License

MIT
