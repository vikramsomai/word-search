# Word Search Game Polish & Audio/Visual Overhaul Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform the Word Search Flutter app into a polished, tactile casual mobile game featuring strict 8-directional line snapping, dynamic musical scale dragging audio, vibrant UI with 3D buttons, celebration victory dialog, custom app icon, and native splash screen.

**Architecture:** 
- A reactive Flutter architecture with `GameProvider` managing state, count-up timer, level progression, and star scoring.
- `SoundService` orchestrating low-latency audio effects (musical scale progression `note_1`..`note_8`, word solved, level win, hint) and haptics.
- `WordGrid` custom painter implementing 8-directional raycasting and rounded translucent capsule rendering.
- `LevelCompleteDialog` providing animated victory fanfare, 3-star ratings, coin roll-up, and confetti.

**Tech Stack:** Flutter 3.4+, Dart, `provider`, `audioplayers`, `google_fonts`, `confetti`, `shared_preferences`.

**Spec:** `docs/superpowers/specs/2026-11-30-word-search-game-polish-design.md`

## Global Constraints
- **Target Device:** Android 15 (API 35) on `23124RN87I`.
- **Audio Performance:** Zero-latency audio cues with pre-caching; support mute/unmute toggle.
- **Visual Design:** Playful Modern Casual aesthetic with soft gradients, rounded corners (20px+), and 3D button depths.

## Review Focus
1. Rapid diagonal swipe off-grid edges must clamp gracefully without throwing range errors.
2. Fast multi-letter drags must play successive scale notes without audio buffer choking or clipping.
3. Level progression beyond available category words must recycle smoothly without failing puzzle generation.
4. Screen rotations / notch cutouts on tall 20:9 displays must not clip the puzzle grid or word bank.
5. Daily challenge must correctly detect local calendar day changes and persist streaks accurately.

---

### Task 1: Audio Engine & Sound Assets Setup

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/services/sound_service.dart`
- Create: `assets/audio/` (sound assets)
- Test: `test/sound_service_test.dart`

- [ ] Add `audioplayers: ^6.1.0` to `pubspec.yaml` and configure `assets/audio/` path.
- [ ] Run `flutter pub get`.
- [ ] Prepare clean game audio assets in `assets/audio/`:
  - `note_1.ogg` through `note_8.ogg` (musical scale notes)
  - `word_found.ogg` (resonant chime)
  - `level_win.ogg` (victory fanfare)
  - `hint.ogg` (magic sparkle)
  - `button_tap.ogg` (tactile click)
  - `coin.ogg` (coin register roll)
- [ ] Implement `SoundService` with audio pooling, volume controls, mute toggle, and scale note tracker.
- [ ] Write unit test in `test/sound_service_test.dart` verifying mute state and sound event triggers.
- [ ] Commit: `feat: audio engine and sound assets setup`

---

### Task 2: Expanded Word Dictionary & Level Progression State

**Files:**
- Modify: `lib/data/categories.dart`
- Modify: `lib/services/puzzle_generator.dart`
- Modify: `lib/providers/game_provider.dart`
- Modify: `lib/services/storage_service.dart`
- Test: `test/game_provider_test.dart`

- [ ] Expand `lib/data/categories.dart` to 8 categories (Animals, Space, Food, Countries, Sports, Technology, Nature, Oceans) with 40+ words each.
- [ ] Update `PuzzleGenerator` with adaptive grid sizing (8x8 to 10x10) based on level number and robust word placement.
- [ ] Update `StorageService` to persist category level, highest stars, daily streak, and audio settings.
- [ ] Update `GameProvider` with:
  - Count-up timer (elapsed seconds)
  - Star rating calculator (1-3 stars based on speed & hints)
  - Level progression (`level` integer per category)
  - Daily challenge streak & local midnight check
  - Integration with `SoundService`
- [ ] Write tests in `test/game_provider_test.dart` for level advancement and star calculation.
- [ ] Commit: `feat: expanded dictionary and progression logic`

---

### Task 3: 8-Directional Snapping Grid & Musical Drag Interaction

**Files:**
- Modify: `lib/widgets/word_grid.dart`
- Test: `test/word_grid_test.dart`

- [ ] Implement 8-directional raycasting from drag start cell in `WordGrid`.
- [ ] Enforce valid straight-line cell interpolation (horizontal, vertical, diagonal).
- [ ] Integrate ascending musical scale note triggers in `SoundService` as finger touches each new cell.
- [ ] Update `GridPainter` to draw smooth translucent capsules (`StrokeCap.round`) with distinct theme colors for found words and active selection.
- [ ] Add cell highlight pop animation on active drag path.
- [ ] Write widget test in `test/word_grid_test.dart` verifying drag selection logic.
- [ ] Commit: `feat: 8-directional snapping grid and musical drag feedback`

---

### Task 4: UI/UX Modern Playful Casual Overhaul

**Files:**
- Modify: `lib/main.dart`
- Modify: `lib/screens/home_screen.dart`
- Modify: `lib/screens/game_screen.dart`

- [ ] Configure global theme in `lib/main.dart` with custom color scheme, rounded shapes, and Nunito/Fredoka typography.
- [ ] Redesign `HomeScreen`:
  - Animated bouncing header with game title.
  - Top app bar with gold coin badge, streak flame, sound mute button, and settings.
  - Prominent Daily Challenge card with countdown timer & streak counter.
  - 8 Category cards with playful emoji/icons, current level badges, and 3D card borders.
- [ ] Redesign `GameScreen`:
  - Header with Category name, Level indicator, pause/sound controls, and coins counter.
  - Elevated puzzle container with rounded shadow border.
  - Animated Word Bank: responsive chips with smooth bounce, strikethrough, and color match when found.
  - Bottom bar with remaining word count and 3D Hint button with badge counter.
- [ ] Commit: `feat: visual overhaul of home and game screens`

---

### Task 5: Victory Celebration Dialog & Rewards

**Files:**
- Create: `lib/widgets/level_complete_dialog.dart`
- Modify: `lib/screens/game_screen.dart`
- Test: `test/level_complete_dialog_test.dart`

- [ ] Create `LevelCompleteDialog`:
  - Scale and fade-in entrance transition.
  - 1 to 3 animated bouncing gold stars based on elapsed time.
  - Animated rolling coin counter (+25 coins).
  - Confetti particle explosion overlay via `ConfettiWidget`.
  - Primary "Next Level" button with tactile press state.
- [ ] Trigger `SoundService.playLevelWin()` on dialog open.
- [ ] Wire dialog into `GameScreen` upon detecting `g.allFound`.
- [ ] Commit: `feat: victory celebration dialog with stars and rewards`

---

### Task 6: App Icon & Native Android Splash Screen

**Files:**
- Create: `assets/icons/app_icon.png`
- Modify: `android/app/src/main/res/mipmap-*/ic_launcher.png`
- Modify: `android/app/src/main/res/drawable/launch_background.xml`
- Modify: `android/app/src/main/res/values/styles.xml`
- Create: `lib/screens/splash_screen.dart`

- [ ] Design and generate high-resolution 3D tile app icon (`assets/icons/app_icon.png`).
- [ ] Configure Android adaptive launcher icons across all densities (`mdpi`, `hdpi`, `xhdpi`, `xxhdpi`, `xxxhdpi`).
- [ ] Configure native Android launch background with matching gradient and game emblem.
- [ ] Implement lightweight animated `SplashScreen` in Flutter that preloads sound assets, initializes storage, and transitions to `HomeScreen`.
- [ ] Commit: `feat: custom app icon and splash screen`

---

### Task 7: Full Verification & Mobile Deployment

**Files:**
- All workspace files

- [ ] Run `flutter analyze` and resolve any linter warnings.
- [ ] Run `flutter test` and verify all tests pass.
- [ ] Run `flutter run -d 6PMBUC69USZXKJXS` (or `flutter install`) on the connected mobile device.
- [ ] Verify game responsiveness, sound effects, touch dragging, and animations live on device.
- [ ] Commit: `chore: verified and deployed to mobile device`
