# Design Document: Word Search Game Polish & Audio/Visual Overhaul

**Date:** 2026-11-30  
**Status:** In Review  
**Topic:** Word Search Mobile Experience Polish, Game Juice, Audio, Icon & Splash Screen  

---

## 1. Intent and Why
The current Word Search application provides basic game logic and puzzle generation, but lacks the tactile feedback, visual charm, audio immersion, and brand presentation of modern commercial mobile games (e.g., *Wordscapes*, *Word Search Pro*). 

The goal of this overhaul is to transform the app into an engaging, "juicy" casual mobile game that feels satisfying on every swipe, sounds rewarding on every word found, and looks polished from launch to level victory on physical mobile devices.

---

## 2. Goals, Non-Goals, and Anti-Goals

### Goals
- **Tactile Grid Mechanics**: Implement smooth, 8-directional line-snapping selection (horizontal, vertical, diagonal) with rounded translucent capsule highlights.
- **Audio & Haptic Feedback**: Add synthesized/embedded game sound effects for cell taps, valid word completion, level completion fanfare, and hint usage, coordinated with haptic feedback.
- **Modern Playful Casual Visual System**: Redesign the Home Screen, Game Screen, and Category Cards with playful casual typography, embossed 3D buttons, pastel gradients, and clear visual hierarchy.
- **Celebration & Rewards**: Design a rewarding Level Clear modal featuring animated 3-star ratings, rolling coin bonuses, and a confetti burst.
- **Game Identity**: Generate and configure a custom high-resolution App Icon (Android adaptive launcher icons) and an engaging Splash Screen.
- **Mobile Execution**: Successfully build, install, and run on the connected Android device (`23124RN87I`, Android 15).

### Non-Goals
- Multiplayer or real-time online matchmaking (remains single-player local / daily challenge).
- In-app purchases / real money transactions (remains in-game earned coin economy).
- Complex backend server infrastructure (all puzzles and progress saved locally via SharedPreferences).

### Anti-Goals
- Cluttered, ad-heavy, or aggressive monetization popups.
- Sluggish frame rates or audio latency during rapid letter dragging.
- Freehand / jagged line dragging that selects illegal irregular cell paths.

---

## 3. Constraints
- **Platform**: Flutter (targeting Android 15 on physical device `23124RN87I`, as well as cross-platform compatibility).
- **Audio Latency**: Sound playback must be instantaneous on letter touches and word completion without stuttering or blocking the UI thread.
- **Screen Form Factors**: Responsive design to accommodate both compact phone screens and taller 20:9 / 21:9 modern mobile displays with notch/safe area handling.

---

## 4. Approaches Considered

### Approach A: Cozy Wooden Board / Classic Newspaper
- *Description*: Emulates a traditional wood-grain game board with brass accents and typewriter/serif typography.
- *Trade-offs*: High nostalgic appeal for older audiences, but lacks high energy and vibrancy for broad casual mobile audiences.

### Approach B: Vibrant Neon Arcade
- *Description*: Dark aesthetic with glowing neon lasers, synth SFX, and cyberpunk grid styling.
- *Trade-offs*: Visually striking, but can cause eye fatigue during extended word-search sessions and clashes with daytime outdoor visibility.

### Approach C: Playful Modern Casual (Chosen & Recommended)
- *Description*: Soft sky and pastel background gradients, tactile 3D rounded button states, vibrant translucent pill highlighters with matching word chips, bouncy micro-animations, and joyful chime/pop sound effects.
- *Why Picked*: Selected by user as the recommended standard across top-chart casual mobile games (such as *Wordscapes* and *Word Search Pro*). Maximizes visual clarity, engagement, and satisfying sensory feedback.

---

## 5. Architectural & Implementation Specifications

### 5.0 Core Gameplay Flow & Rules
- **Category & Level Progression**:
  - Each category features progressive levels (Level 1, 2, 3...).
  - Difficulty increases naturally as levels advance (e.g., larger grids 8x8 -> 10x10, more hidden words).
  - Dictionary in `categories.dart` expanded to 50+ curated words per category to ensure replayability without immediate repeats.
  - Tapping "Next Level" seamlessly generates the next level in that category.
- **Daily Challenge**:
  - Locks to one special puzzle per calendar day (synced to local device midnight).
  - Completing it awards 50 bonus coins and increments the daily streak (`🔥 Streak: X`).
  - Once completed for the day, the card displays a "Completed" badge and a countdown to tomorrow.
- **Timer & Scoring Mode**:
  - Primary mode uses an elapsed count-up timer for relaxed casual gameplay (zero frustrating loss loops).
  - Star rating on level clear is awarded based on speed and hint usage:
    - 3 Stars: Solved quickly with 0 hints.
    - 2 Stars: Solved with 1 hint or average time.
    - 1 Star: Solved taking longer or using multiple hints.
  - Optional Arcade Time-Attack mode can be toggled if players want high-intensity countdown challenges.

### 5.1 Grid Drag & Line Snapping Engine
- **Constraint-Based 8-Directional Snapping**:
  - When the user touches a start cell $(r_0, c_0)$ and drags to current touch $(x, y)$, calculate the delta $(\Delta x, \Delta y)$ from the center of the start cell.
  - Determine the closest of the 8 canonical ray directions:
    - Horizontal: $(0, 1), (0, -1)$
    - Vertical: $(1, 0), (-1, 0)$
    - Diagonal: $(1, 1), (1, -1), (-1, 1), (-1, -1)$
  - Project the drag distance along that snapped vector to determine the endpoint cell $(r_1, c_1)$.
  - Interpolate all cells between $(r_0, c_0)$ and $(r_1, c_1)$ into the active selection list.
  - Draw a smooth capsule with `StrokeCap.round` along the snapped line segment with vibrant translucency and an inner glow/border.

### 5.2 Sound & Haptics Engine (`SoundService`)
Inspired directly by reference games `com.mobilegame.wordsearch` and `com.playvalve.wsjourney` installed on the target device:
- **Dynamic Musical Scale Letter Dragging**:
  - As the player drags through consecutive letters in a selection, each letter triggers an ascending pitch note (C4, D4, E4, F4, G4, A4, B4, C5...) with light haptic feedback. This produces the signature rewarding "instrument / glockenspiel" tactile drag feel found in `com.mobilegame.wordsearch`.
- **Game Sound Event Suite**:
  - `word_found`: Uplifting resonant chime chord confirming a valid word.
  - `level_win`: Triumphant celebratory fanfare when all words are discovered.
  - `hint`: Magical chime/sparkle effect when illuminating a hidden word.
  - `button_tap`: Crisp tactile pop on UI buttons.
  - `coin_reward`: Rapid coin counter roll SFX during victory bonus collection.
- State persistence: Audio mute/unmute toggle in settings, remembered via `StorageService`.

### 5.3 UI & Visual Overhaul
- **Home Screen**:
  - Hero header with bouncing animated game title.
  - Daily challenge card with golden badge, streak indicator, and countdown timer.
  - Category selector with themed emoji/icons, completion badges, and difficulty chips.
  - Polished top bar displaying current coins with gold gradient container and settings gear.
- **Game Screen**:
  - Clear header with Category, Level, Pause, and Hint buttons.
  - Interactive grid placed in an elevated, rounded card with subtle inner shadow.
  - Dynamic Word Bank: Words presented as pill chips that smoothly animate with bounce + strikethrough + color transition upon discovery.
  - Bottom action bar with remaining word count and hint bulb button with badge.
- **Victory Modal (`LevelCompleteDialog`)**:
  - Animated dialog overlay with scale-in transition.
  - 1 to 3 animated bouncing gold stars based on completion time / hints used.
  - Coins earned counter rolling up (`+25 🪙`).
  - Confetti burst overlay.
  - Primary "Next Level" button with bouncy 3D press effect.

### 5.4 App Icon & Splash Screen
- **App Icon**:
  - Clean, high-impact vector artwork featuring 3D letter tiles ("W", "O", "R", "D") with a magnifying glass and playful gradient background.
  - Configure Android adaptive icons (`mipmap-hdpi`, `mipmap-xhdpi`, `mipmap-xxhdpi`, `mipmap-xxxhdpi`).
- **Splash Screen**:
  - Dedicated animated splash screen loading assets, initializing storage, and smoothly transitioning into the main menu.

---

## 6. What's Left to the Builder
- Precise easing curves and millisecond durations for letter bounce (`Curves.easeOutBack`, 300ms).
- Exact color assignments for multiple found word highlight trails (distinct high-contrast pastel palette: Mint, Sky Blue, Coral, Lavender, Gold, Emerald).
- Audio frequency synthesis parameters if generating standalone clean audio waveforms.
- Folder placement of audio assets (`assets/audio/`) and icons (`assets/icons/`) registered in `pubspec.yaml`.
