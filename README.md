# Frontal

Privacy-first AI assistant for Pakistani students, teachers, and professionals. This repo is the Flutter client. First screens are UI-only: splash, sign-in, local model install, and chat. There is no real auth, download, or inference yet.

## Stack

- Flutter 3.50 / Dart 3.14, pinned in `mise.toml`
- Inter (ChatGPT-like UI sans), bundled in `assets/fonts/`
- Lucide icons via `lucide_icons_flutter`
- `go_router` for navigation
- Theme tokens in `lib/theme/` so later palettes switch the whole app

## Run

From the repo root (mise pins Flutter and sets `CHROME_EXECUTABLE` for Chrome):

```bash
mise trust
flutter config --enable-web
flutter pub get
flutter devices
```

Web (no CMake):

```bash
flutter run -d chrome
```

Linux desktop (needs CMake and ninja on Arch: `sudo pacman -S cmake ninja`):

```bash
flutter run -d linux
```

If `flutter devices` does not list Chrome, run once: `flutter config --enable-web`. If it still fails, `export CHROME_EXECUTABLE=/usr/bin/google-chrome-stable` (or use `mise exec -- flutter …` so mise applies `[env]`).

If Chrome logs `Shader compilation error` with `(unknown error)` but the UI still looks fine, it is usually a Skia/ANGLE WebGL quirk on Linux. Stop the app, run `flutter clean`, then `flutter run -d chrome` again (full run, not only hot restart). If icons or the logo look wrong, try another browser or Linux desktop: `flutter run -d linux`.

Analyze and tests:

```bash
dart format .
flutter analyze
flutter test
```

## Screens

1. Splash → Auth
2. Continue with Google / without an account → Model install (mocked download)
3. Skip or finish download → Chat (seeded history, stub replies)

## Agent rules

Project rules live in `.cursor/rules/`. Do not write comments in source. Do not commit, push, or open PRs from the agent; paste copyable bash in chat instead.
