# Aptitude Lab

A Flutter practice app for competitive-exam aptitude: timed drills, a 90-second
blitz, and reflex mini-games, with a passbook and weak-area analysis on top.

## Structure

| Path | What lives there |
| --- | --- |
| `lib/models/` | `Question`, `Section`, `PassbookEntry`, `WeakAreaStat` |
| `lib/data/content.dart` | Syllabus sections and the question bank |
| `lib/engine/drill_engine.dart` | Grading and scoring for drills and blitz (`resolve()`) |
| `lib/engine/reflex_game_logic.dart` | Shared Game Lab machinery (`resolve()`, lives, streaks) |
| `lib/state/app_state.dart` | Passbook, topic stats, blitz record, negative-marking flag |
| `lib/services/` | Leaderboard and other outside-world integrations |
| `lib/screens/` | Home, Sections, Drill, Blitz, Game Lab, Progress, Ranks, Settings |

## Running

```sh
flutter pub get
flutter run
```

## Checks

```sh
flutter analyze
flutter test
```

To run the web build in a sandbox without CDN access, add
`--no-web-resources-cdn` so CanvasKit is served from the build output.
