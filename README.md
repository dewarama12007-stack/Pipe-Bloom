# Pipe Bloom

<p align="center">
  <img src="assets/branding/app_icon.png" alt="Pipe Bloom App Icon" width="128" />
</p>

**Pipe Bloom** is a calm, offline pipe-connecting puzzle game for Android built with Flutter. Tap tiles to rotate glossy ceramic-and-brass pipes, guide glowing aqua water from the spring spout to every flower bud, and watch the garden bloom inside a serene **Liquid Glass** interface.

---

## Visual Overview & Screenshots

| App Icon (Adaptive Master) | Splash Emblem |
| :---: | :---: |
| ![Pipe Bloom App Icon](assets/branding/app_icon.png) | ![Pipe Bloom Splash Emblem](assets/branding/splash_logo.png) |

> Ready-to-use Play Store screenshot capture specifications (`01_main_menu.png` through `07_settings_id.png` + `1024×500` feature graphic) are documented in [docs/STORE_LISTING.md](docs/STORE_LISTING.md).

---

## Features

- **30 Deterministic Levels across 3 Worlds**:
  - **Spring Meadow** (Levels 1–10, 4×4 to 5×5)
  - **Lotus Pond** (Levels 11–20, 5×5 to 6×6)
  - **Sakura Hill** (Levels 21–30, 6×6 to 7×7)
- **Liquid Glass UI & Tactile Game Art**: Frosted glass panels paired with solid, high-contrast glossy pipes, staggered tile-by-tile aqua water flow, droplet splashes, and animated petal blooms.
- **100% Offline & Privacy-Friendly**: No backend, no ads, no trackers, and no network permissions in release builds. Progress and settings persist locally via `shared_preferences`.
- **Player-Friendly Assist Tools**: Unlimited undo, smart frontier-first hint finder, restart, and a skippable 3-level onboarding tutorial.
- **Audio & Haptics**: Dedicated preloaded 44.1 kHz low-latency `SoundPool` SFX voice pools (spam-proof rotate, water connect, bloom, win, locked, undo, hint, button tap), looping F-Major ambient garden soundtrack that auto-pauses in background, and configurable vibration feedback.
- **Bilingual & Accessible**: Live **English** and **Bahasa Indonesia** switching, high-contrast non-color water flow beads for colorblind accessibility, rich TalkBack semantics, and large-font layout safety.

---

## Game Rules

1. **Rotate Pipes**: Tap any unlocked pipe tile to rotate it **90° clockwise**. Locked anchor pipes show a small brass padlock and cannot rotate.
2. **Connect Water**: Water flows from the brass source through adjacent tiles only when **both** neighboring edges open toward each other.
3. **Bloom All Flowers**: Every flower bud reached by water blooms. Complete the level when **all** flowers on the board are blooming.
4. **Earn 1–3 Stars**:
   - **3 Stars**: `moves <= parMoves`
   - **2 Stars**: `moves <= parMoves * 1.5`
   - **1 Star**: Completed above `parMoves * 1.5`

---

## Tech Stack

- **Framework**: Flutter (latest stable) & Dart (null-safe)
- **State Management**: `provider` (`ChangeNotifier` + per-tile `ValueNotifier` updates)
- **Local Storage**: `shared_preferences` (corruption-safe JSON persistence)
- **Typography**: `google_fonts` (`Nunito`)
- **Audio**: `audioplayers` (pooled low-latency SFX + looping BGM)
- **Linting**: `flutter_lints` with strict Dart analyzer settings (`strict-casts`, `strict-inference`, `strict-raw-types`)

---

## Architecture

Game mechanics live in **pure Dart** (`lib/game/`, zero Flutter imports) completely decoupled from UI rendering and state controllers:

```text
lib/
├── main.dart                     # Portrait lock, system UI, storage hydration
├── app.dart                      # Root MultiProvider, lifecycle observer, MaterialApp
├── core/
│   ├── audio/                    # AudioBackend, SfxVoicePool & AudioService
│   ├── constants/                # Named route paths
│   ├── l10n/                     # Offline English / Indonesian localization
│   ├── state/                    # ProgressController & SettingsController
│   ├── storage/                  # Corruption-safe ProgressRepository
│   ├── theme/                    # Color, 8pt spacing, shadow & typography tokens
│   └── utils/                    # Fade+scale AppRouter & vibration-aware AppHaptics
├── game/                         # Pure Dart ONLY (no package:flutter imports)
│   ├── models/                   # PipeType, Direction, GridPos, Tile, Board, FlowResult
│   ├── engine/                   # O(R*C) BFS FlowCalculator, GameEngine, StarRating
│   └── levels/                   # Deterministic PRNG, solvable generator, 30-level catalog, hints
├── features/
│   ├── menu/                     # Branded Main Menu & petal logo
│   ├── level_select/             # 3-world tabs & glass level grid
│   ├── gameplay/                 # GameController, CustomPainters, HUD, Pause/Win/Tutorial
│   ├── settings/                 # Audio, haptics & language settings
│   └── design_gallery/           # Debug Liquid Glass showcase screen
└── shared/
    ├── glass/                    # GlassCard, GlassButton, GlassIconButton, GlassTopBar, GlassDialog
    └── widgets/                  # Parallax RepaintBoundary GardenBackground
```

---

## How to Run

### Prerequisites
- Flutter SDK (stable) with Android SDK / Android Studio installed
- An Android emulator or USB-debugging Android device

### Run Locally
```bash
git clone https://github.com/dewarama12007-stack/Pipe-Bloom.git
cd Pipe-Bloom
flutter pub get
flutter run
```

### Run Static Analysis & Tests
```bash
flutter analyze
flutter test
```
*(If your workstation sets `HTTP_PROXY` without excluding loopback, run tests with `NO_PROXY=localhost,127.0.0.1`.)*

---

## How to Build for Release (Android)

### 1. Create a Release Keystore (one-time)
Run `keytool` (included with JDK 17+) and store the resulting `.jks` file safely **outside** version control:

```bash
keytool -genkey -v -keystore android/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### 2. Configure `android/key.properties` (never commit)
Copy [android/key.properties.example](android/key.properties.example) to `android/key.properties` and fill in your credentials:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=upload-keystore.jks
```

> `android/key.properties`, `*.jks`, and `*.keystore` are excluded in `.gitignore`. Never commit signing keys or passwords.

### 3. Build Release APK & App Bundle (AAB)
```bash
# Universal release APK (R8 code & resource shrinking enabled)
flutter build apk --release

# Google Play App Bundle (recommended for Play Store upload)
flutter build appbundle --release
```

Outputs:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

### Customizing Audio & Branding Assets
- All 9 studio-tuned F-Major audio assets live under `assets/audio/`: `bgm_garden_loop.wav` (24s seamless stereo loop) and 8 crisp 44.1 kHz SFX (`sfx_rotate.wav`, `sfx_water_connect.wav`, `sfx_bloom.wav`, `sfx_win.wav`, `sfx_button_tap.wav`, `sfx_locked.wav`, `sfx_undo.wav`, `sfx_hint.wav`). Replace any file keeping the same filename.
- Master launcher icon & splash artwork live in `assets/branding/` with ready-to-run configs in `flutter_launcher_icons.yaml` and `flutter_native_splash.yaml`.

---

## QA & Store Assets

- Manual QA checklist: [QA_CHECKLIST.md](QA_CHECKLIST.md)
- Store listing copy, privacy policy draft, and screenshot guide: [docs/STORE_LISTING.md](docs/STORE_LISTING.md)
