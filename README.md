# Aptitude Lab

A Flutter practice app for competitive-exam aptitude: timed drills, a 90-second
blitz, and reflex mini-games, with a passbook, weak-area analysis and a
leaderboard on top.

## Running

```sh
flutter pub get
flutter run
```

```sh
flutter analyze
flutter test
```

To run the web build somewhere without CDN access, add `--no-web-resources-cdn`
so CanvasKit is served from the build output.

## Structure

| Path | What lives there |
| --- | --- |
| `lib/models/` | `Question`, `Section`, `PassbookEntry`, `WeakAreaStat` |
| `lib/data/content.dart` | Syllabus sections and the question bank |
| `lib/engine/drill_engine.dart` | Grading and scoring for drills and blitz (`resolve()`) |
| `lib/engine/reflex_game_logic.dart` | Shared Game Lab machinery (`resolve()`, lives, streaks) |
| `lib/state/app_state.dart` | Passbook, topic stats, records, settings, entitlement |
| `lib/state/app_storage.dart` | `shared_preferences` persistence |
| `lib/services/` | Sound, ads, billing and leaderboard integrations |
| `lib/screens/` | Home, Sections, Drill, Blitz, Game Lab, Progress, Ranks, Settings, Paywall |

`AppState` is a `ChangeNotifier` provided above `MaterialApp`; screens read it
with `context.watch` / `context.read`. Every mutation persists itself, so no
screen deals with storage.

Platform-only SDKs (`google_mobile_ads`, `in_app_purchase`) sit behind
interfaces chosen by conditional export, so the web build compiles and simply
runs without ads or billing.

## Before release

Everything below ships with placeholders that are safe to develop against but
must be replaced.

### Icon and splash

Placeholder art lives in `assets/icon/`. Replace the three PNGs in place, then:

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

- `icon.png` — full-bleed launcher art (1024×1024)
- `icon_foreground.png` — inset, so Android's adaptive mask cannot clip it
- `splash.png` — the splash mark

### Sounds

`assets/sounds/correct.wav` and `wrong.wav` are synthesised tones, generated
rather than sampled, so there is nothing to license. Swap the two files; no code
changes needed.

### AdMob

Currently wired to Google's public **test** ad units — the only ones safe to
click during development. Replace:

- unit ids in `lib/services/ads/ads_mobile.dart`
- app id in `android/app/src/main/AndroidManifest.xml`
- app id in `ios/Runner/Info.plist` (`GADApplicationIdentifier`)

A banner sits below the home content; an interstitial runs after every third
completed drill or blitz round. Game Lab runs do not count toward that.

### In-app purchase

One non-consumable, `unlock_full_access`, gates the Game Lab, every section past
the first three, and ad serving. Create the product with that exact id in both
Play Console and App Store Connect.

Receipts are trusted locally. A production build should verify them
server-side; the spot is marked in `lib/services/purchase/purchase_store.dart`.

### Firebase leaderboard

Not configured. Until it is, the Ranks tab falls back to a local practice board
and the app logs one line saying so — nothing breaks.

```sh
dart pub global activate flutterfire_cli
flutterfire configure
```

On Android and iOS that writes the platform config files and the existing
`Firebase.initializeApp()` call picks them up unchanged. For web, pass the
generated `DefaultFirebaseOptions.currentPlatform` to that call in
`lib/services/firestore_leaderboard_service.dart`.

Then, in the Firebase console:

1. Enable **Anonymous** sign-in under Authentication.
2. Create the composite index Firestore will ask for on first query:
   collection `leaderboard`, fields `accuracy` desc + `questions` desc.
3. Apply rules along these lines — a player may only write their own row:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /leaderboard/{uid} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

Ranking is by lifetime accuracy, with question count as the tie-breaker. A
player is not ranked until they have answered `leaderboardMinQuestions` (10)
questions, so one lucky answer cannot sit at the top on 100%.

Client-written scores are trustworthy only as far as the client is; move the
write behind a Cloud Function if the board ever needs to be authoritative.
