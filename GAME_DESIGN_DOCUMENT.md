# 📖 Word Search Game — Master Game Design Document (GDD)

> **Version:** 2.0.0  
> **Platform:** Android (Flutter 3.24+ / Dart 3.4+)  
> **Target Device:** Android 10+ (Verified on Xiaomi `23124RN87I` / API 35)  
> **Package ID:** `com.stellorin.wordsearch.puzzle`

---

## 📑 Table of Contents
1. [Executive Summary & Core Loop](#1-executive-summary--core-loop)
2. [Screen-by-Screen Architecture](#2-screen-by-screen-architecture)
   - [Splash Screen](#21-splash-screen)
   - [Home Screen & Sinuous Stage Map](#22-home-screen--sinuous-stage-map)
   - [Game Screen & Board Arena](#23-game-screen--board-arena)
   - [Level Complete Victory Screen](#24-level-complete-victory-screen)
   - [Pause & Settings Dialog](#25-pause--settings-dialog)
3. [Core Gameplay Mechanics & Algorithms](#3-core-gameplay-mechanics--algorithms)
   - [Puzzle Generation Algorithm](#31-puzzle-generation-algorithm)
   - [Active Drag Selection Engine](#32-active-drag-selection-engine)
   - [Celebratory Particle Burst Engine](#33-celebratory-particle-burst-engine)
4. [100 Diverse Stages System](#4-100-diverse-stages-system)
   - [Progression Architecture & Milestones](#41-progression-architecture--milestones)
   - [Word Pool Asset Architecture](#42-word-pool-asset-architecture)
5. [Audio & Sound Design](#5-audio--sound-design)
   - [Interactive Musical Note Scaling](#51-interactive-musical-note-scaling)
   - [Ambient BGM Loop](#52-ambient-bgm-loop)
6. [Monetization & Google AdMob Integration](#6-monetization--google-admob-integration)
   - [Official Google AdMob Test IDs](#61-official-google-admob-test-ids)
   - [Pacing & Frequency Capping Rules](#62-pacing--frequency-capping-rules)
   - [Rewarded Video Economy](#63-rewarded-video-economy)
7. [Visual Identity, Theme & Design System](#7-visual-identity-theme--design-system)
   - [App Icon Design Philosophy](#71-app-icon-design-philosophy)
   - [Color Palettes (Daylight Porcelain vs Midnight Slate)](#72-color-palettes)
   - [Typography Hierarchy](#73-typography-hierarchy)
8. [Codebase Architecture & File Structure](#8-codebase-architecture--file-structure)

---

## 1. Executive Summary & Core Loop

Word Search is a high-craft casual mobile puzzle game designed to rival top-tier word puzzle titles (*Word Search by MobilityWare*, *Wordscapes*, *Words of Wonders*). It combines fluid tactile drag interactions, dynamic particle physics, satisfying musical feedback, and a 100-stage adventure journey.

```mermaid
flowchart LR
    A[Launch App / Splash Screen] --> B[Home Stage Map: 100 Stages]
    B --> C[Enter Stage Board Arena]
    C --> D[Active Drag Word Selection]
    D -->|Word Solved| E[Celebration Particle Burst + Chip Pop]
    E -->|All Words Found| F[Level Complete Victory Dialog]
    F -->|Optional: 2X Rewarded Ad| G[Coin Reward Boost]
    F -->|Next Stage Transition| H{Pacing Check: Interstitial Ad?}
    H -->|Eligible & Cooldown Met| I[Show Paced Interstitial Ad]
    H -->|Grace / Cooldown Active| J[Direct Transition]
    I --> B
    J --> B
```

---

## 2. Screen-by-Screen Architecture

### 2.1 Splash Screen (`lib/screens/splash_screen.dart`)
* **Purpose:** Brand impression and seamless background asset initialization.
* **Visual Components:**
  * **Redesigned 3D Game Icon:** 150×150 px high-res game icon enclosed in a beveled rounded rectangle (`BorderRadius.circular(36)`), layered with an electric cyan halo shadow (`#38BDF8` with 0.45 opacity, 36 blur radius) and deep drop shadow.
  * **Elastic Scale Entrance:** Smooth bounce-in powered by `CurvedAnimation(curve: Curves.elasticOut)`.
  * **Brand Typography:** "WORD SEARCH" in bold `GoogleFonts.fredoka` (38sp, white, dual-shadow glow) paired with golden banner tagline `✨ 100 PUZZLE ADVENTURES ✨`.
  * **Dynamic Sweeping Loading Bar:** Pill-shaped progress track with an animated tri-color gradient fill (`#FFB300` Sunset Gold &rarr; `#00E676` Emerald Green &rarr; `#00E5FF` Neon Cyan) smoothly sweeping from 0% to 100% with real-time percentage text.
  * **Exit Transition:** Seamless cross-fade route into `HomeScreen`.

---

### 2.2 Home Screen & Sinuous Stage Map (`lib/screens/home_screen.dart`)
* **Purpose:** Level selection, stage progression visualization, player inventory status, and game mode entry.
* **Visual Components:**
  * **Sinuous Winding Road Map:** An infinite-scrolling vertical path that renders **all 100 stages** interconnected by sinusoidal dashed bezier curves.
  * **Stage Nodes:**
    * *Completed Stages:* Crisp green circles with checkmarks (`✓`) or stars.
    * *Current Active Stage:* Pulsing cyan/blue circle with play indicator, theme emoji, and stage percentage badge.
    * *Locked Stages:* Subdued slate nodes with lock icons (`🔒`).
    * *Milestone Crown Stages (10, 20, 30... 100):* Highlighted with golden crown emblems (`👑`) and elevated drop shadows.
  * **Top Header Bar:**
    * "Levels" title header in bold Fredoka.
    * Coin bank pill counter displaying player balance (`🪙 180`).
    * Settings gear button triggering the `PauseDialog`.
  * **Floating Bottom Action Dock:**
    * **`PLAY LEVEL X` Button:** Large high-contrast green action button launching the player directly into their highest unlocked stage.
    * **`DAILY CHALLENGE` Button:** Circular badge with calendar icon and notification pip for daily puzzles.

---

### 2.3 Game Screen & Board Arena (`lib/screens/game_screen.dart`)
* **Purpose:** Core puzzle gameplay arena where players search and connect letters.
* **Visual Components:**
  * **Top Navigation Bar:**
    * Back navigation button with tactile click.
    * Stage Category Name (e.g. *Baking*, *Space Exploration*, *Dinosaurs*) + Stage Number subtitle.
    * Extra Word Book Icon (`📖`): Player-initiated rewarded video ad granting `+50 Bonus Coins 🪙`.
    * Coin Bank / Hint Button (`💡`): Displays available hints. If hints = 0 and coins < 10, clicking prompts the player to watch an official AdMob rewarded video ad for a free hint.
    * Restart Level Button (`⟳`).
  * **Dynamic Word Bank Tray:**
    * Displays target words as styled chips (`_WordBankChip`).
    * *Unfound State:* Clean card pill with bold uppercase word.
    * *Solved State:* Scales up with an elastic bounce (`1.0 &rarr; 1.25 &rarr; 1.0`), flashes emerald green, strikes through the word text, and settles into a muted solved state.
  * **Interactive Word Grid Arena (`lib/widgets/word_grid.dart`):**
    * High-contrast card container with rounded corners and subtle drop shadow.
    * Automatic sizing based on available viewport width and height (`min(maxWidth, maxHeight)`).
    * Large letter tiles (font size scales dynamically between 20sp and 34sp).
    * Daylight Mode: Dark slate text (`#0F172A`) on white/ice tile background.
    * Midnight Mode: High-contrast pure white text (`#FFFFFF`) with `FontWeight.w900` on dark navy background (`#1E293B`).

---

### 2.4 Level Complete Victory Screen (`lib/widgets/level_complete_dialog.dart`)
* **Purpose:** Celebratory milestone payoff upon finding all words in a puzzle.
* **Visual Components:**
  * **Confetti Fireworks:** Multi-color particle shower shooting across the screen via `ConfettiWidget`.
  * **Elastic Stage Emblem Drop:** The stage crown emblem bounces down from top with spring physics (`Curves.elasticOut`).
  * **Staggered Star Rating:** 3 golden stars popping in sequentially with scale animations based on elapsed time and hint usage.
  * **Animated Progress Bar Sweep:** Progress meter fills dynamically from old stage completion % to new stage completion %.
  * **Floating Coin Pop Badge:** `+15 Coins Earned 🪙` badge with floating bounce animation.
  * **2X Rewarded Ad Option:** High-visibility gold button: **`🎁 2X COINS (+30 🪙) • WATCH AD`** (triggers AdMob rewarded video ad).
  * **Next Stage Button:** Large vibrant blue action button advancing the player to the next stage (with interstitial pacing check).

---

### 2.5 Pause & Settings Dialog (`lib/widgets/pause_dialog.dart`)
* **Purpose:** In-game configuration, audio toggles, theme switching, and quit options.
* **Visual Components:**
  * **Sound Effects Toggle:** On/Off button with volume icon.
  * **Background Music (BGM) Toggle:** Musical note icon toggle.
  * **Theme Switcher:** Dual Sun (`☀️ Day`) and Moon (`🌙 Night`) pills that dynamically update the entire app theme and persist in `SharedPreferences`.
  * **Resume / Home Buttons:** Fast return to board or level map.

---

## 3. Core Gameplay Mechanics & Algorithms

### 3.1 Puzzle Generation Algorithm (`lib/services/puzzle_generator.dart`)
The puzzle generator creates guaranteed-solvable grids with the following logic:
1. **Target Grid Sizing:** Configured per stage from 6×6 (beginner stages) up to 10×10 (milestone champion stages).
2. **Word Insertion:**
   - Evaluates 8 possible directions:
     - Horizontal: Left-to-Right (`0, 1`), Right-to-Left (`0, -1`)
     - Vertical: Top-to-Bottom (`1, 0`), Bottom-to-Top (`-1, 0`)
     - Diagonal: 4 diagonal quadrants (`1, 1`, `1, -1`, `-1, 1`, `-1, -1`)
   - Randomized placement attempts with collision verification (overlapping letters must be identical).
3. **Filler Letter Generation:** Unoccupied grid cells are populated with weighted random alphabet characters ensuring balanced puzzle density.

---

### 3.2 Active Drag Selection Engine (`lib/widgets/word_grid.dart`)
* **Touch Coordinates to Grid Translation:** Converts pointer offset to normalized grid indices with a safety buffer margin (`+ 0.35` cell margin) preventing accidental drag drops.
* **Angle & Direction Snapping:** Real-time vector math calculates whether drag motion is strictly horizontal, vertical, or diagonal (45°), locking the drag ray along valid geometric axes.
* **Active Shimmer Pulse (`_pulseCtrl`):** An animated controller continuously oscillates the selection capsule's width and neon halo, providing visual feedback that the drag is active.
* **Micro-Bounce & Haptic Ticks:** As the drag crosshairs enter a new letter tile, a subtle scale bounce and haptic click sound trigger.

---

### 3.3 Celebratory Particle Burst Engine (`GridParticle`)
When a valid word is confirmed:
1. The bounding box of the solved word is computed in local screen coordinates.
2. **24 Sparkle Particles** (`GridParticle`) are spawned at the center point.
3. Each particle is initialized with:
   - Random trajectory angle ($0$ to $2\pi$)
   - Random initial velocity ($120$ to $280$ px/sec)
   - Dynamic gravity decay pulling downward
   - Palette colors: Emerald Green (`#00E676`), Imperial Gold (`#FFD700`), Neon Cyan (`#00E5FF`), and Hot Pink (`#FF4081`).
4. Over a 650ms window, particles explode outward, decelerate, and fade to zero opacity.

---

## 4. 100 Diverse Stages System

### 4.1 Progression Architecture & Milestones
The game features **100 handcrafted stages**, split into distinct difficulty brackets:

| Stage Range | Grid Dimension | Word Count | Difficulty Tier | Sample Categories | Milestone Marker |
|---|---|---|---|---|---|
| **Stages 1 – 15** | 6×6 | 5 – 6 words | Easy / Onboarding | Baking, Space, Safari, Fruits, Ocean | Stage 10: 👑 Milestone |
| **Stages 16 – 40** | 7×7 | 6 – 7 words | Intermediate | Dinosaurs, Magic, Pyramids, Medieval, Music | Stage 20, 30, 40: 👑 Milestone |
| **Stages 41 – 70** | 8×8 | 7 – 8 words | Advanced | Atlantis, Cyberpunk, Volcano, Detective, Insects | Stage 50, 60, 70: 👑 Milestone |
| **Stages 71 – 90** | 9×9 | 8 – 9 words | Expert | Galaxy, Mythology, Chemistry, Rainforest, Art | Stage 80, 90: 👑 Milestone |
| **Stages 91 – 100** | 10×10 | 9 – 10 words | Master Champion | Quantum, Grand Champion, Zodiac, Cosmos | Stage 100: 🏆 Grand Finale |

---

### 4.2 Word Pool Asset Architecture (`assets/data/stages_100.json`)
* **Zero-AST Overhead:** In-memory Dart code literals with thousands of strings can exhaust mobile compilers. To ensure instant compilation and zero heap bloat, word pools (16 curated words per stage, totaling 1,600 unique words) are stored in a compact JSON asset:
  ```json
  {
    "stage_1": ["COOKIE", "FLOUR", "MUFFIN", "DONUT", "BREAD", "CAKE", ...],
    "stage_2": ["STAR", "MOON", "COMET", "ORBIT", "PLANET", "SOLAR", ...],
    ...
    "stage_100": ["CHAMPION", "VICTORY", "TRIUMPH", "MASTERY", "LEGEND", ...]
  }
  ```
* **Asynchronous Preloading:** Loaded into memory at startup via `loadStageWordsAsset()` in `lib/data/stages_data.dart`.

---

## 5. Audio & Sound Design

### 5.1 Interactive Musical Note Scaling
Rather than monotonous clicks, dragging across letters triggers ascending musical notes from the **Pentatonic Scale** ($C_4 \rightarrow D_4 \rightarrow E_4 \rightarrow G_4 \rightarrow A_4 \rightarrow C_5$):
* **Note Progression:** 1st letter: Root pitch (1.0) &rarr; 2nd letter: 1.12 &rarr; 3rd letter: 1.25 &rarr; 4th letter: 1.50 &rarr; 5th letter: 1.68 &rarr; 6th letter: 2.00.
* **Word Solved Chime:** A resonant dual-tone bell chime.
* **Level Win Fanfare:** A rich celebratory orchestral harp arpeggio.

---

### 5.2 Ambient BGM Loop (`lib/services/sound_service.dart`)
* Seamless looping background soundtrack recorded in crystal-clear ambient marimba and celestial tones.
* Automatically pauses when app moves to background or when user toggles BGM off in settings.

---

## 6. Monetization & Google AdMob Integration

### 6.1 Official Google AdMob Test IDs
Integrated using the official Google Mobile Ads SDK for Flutter (`google_mobile_ads: ^5.2.0`):

| Ad Unit | Official Test Ad Unit ID | Purpose in Game |
|---|---|---|
| **Application ID** | `ca-app-pub-3940256099942544~3347511713` | Declared in `AndroidManifest.xml` |
| **Banner Ad** | `ca-app-pub-3940256099942544/6300978111` | Optional docked banner below board arena |
| **Interstitial Ad** | `ca-app-pub-3940256099942544/1033173712` | Transition ad between level completions |
| **Rewarded Video Ad** | `ca-app-pub-3940256099942544/5224354917` | High-value opt-in rewards (2X coins, hints) |

---

### 6.2 Pacing & Frequency Capping Rules (`AdService`)
Strict monetization pacing is enforced in `lib/services/ad_service.dart` to maximize player retention:
1. **Onboarding Grace Period:** Zero interstitial ads on **Levels 1 and 2**. New players enjoy uninterrupted gameplay during their first impressions.
2. **Frequency Capping:** Maximum of **1 interstitial ad every 2 completed stages**.
3. **Time-Based Cooldown:** Minimum of **45 seconds** between interstitial ad impressions.
4. **Zero Drag Interruption:** Ads are strictly banned while a user is inside the game board arena; ads only trigger on explicit modal transitions (`NEXT LEVEL` button).

---

### 6.3 Rewarded Video Economy
All rewarded video ads are **100% player-initiated** and provide immediate high utility:
* **2X Victory Coins (`+30 🪙`):** Triples completion earnings on the `LevelCompleteDialog`.
* **Bonus Book (`+50 🪙`):** Top header book icon grants 50 coins for watching a sponsor video.
* **Free Hint (`💡`):** Automatically offered when player hints reach 0 and coins fall below 10.

---

## 7. Visual Identity, Theme & Design System

### 7.1 App Icon Design Philosophy
* **Master Canvas:** 1024×1024 px high-contrast square with safe-area compliance for Android circular adaptive masks.
* **Icon Composition:**
  * **Background:** Deep Royal Sapphire (`#0A192F` to `#1E40AF`) with glowing cyan rim lighting and twinkling diamond stars.
  * **3D Game Board:** Beveled ice-white container holding a 4×4 letter matrix.
  * **Solved Word Capsule:** The top row spells **`[W] [O] [R] [D]`** enclosed in a vibrant Sunset Amber highlighter capsule (`#FF9100` to `#FFC400`) with white glossy specular curves.
  * **Golden Magnifying Glass:** Positioned diagonally at the bottom right corner with a golden metallic ring, crystal glass reflection, and starburst lens flare.

---

### 7.2 Color Palettes

```mermaid
classDiagram
    class DaylightPorcelain {
        +Background: #F0F4FF (Ice Blue)
        +CardSurface: #FFFFFF (Pure White)
        +TileText: #0F172A (Deep Slate)
        +AccentBlue: #2563EB (Royal Azure)
        +SelectionPill: #FFB300 (Sunset Amber)
    }
    class MidnightSlate {
        +Background: #0B1120 (Cosmic Navy)
        +CardSurface: #1E293B (Dark Slate)
        +TileText: #FFFFFF (High-Contrast White)
        +AccentCyan: #38BDF8 (Electric Sky)
        +SelectionPill: #00E676 (Neon Emerald)
    }
```

---

### 7.3 Typography Hierarchy
* **Display & Game Titles:** `GoogleFonts.fredoka` (Weights: 600 SemiBold, 700 Bold) — Playful, rounded geometric sans-serif that renders cleanly across low and high DPI screens.
* **Body, Subtitles & Dialogs:** `GoogleFonts.nunito` (Weights: 500 Medium, 600 SemiBold, 700 Bold) — Highly legible humanist typography for numbers, word lists, and button labels.

---

## 8. Codebase Architecture & File Structure

```
word_search_game/
├── assets/
│   ├── audio/                     # Low-latency SFX & ambient marimba BGM loop
│   ├── data/
│   │   └── stages_100.json        # Curated 16-word pools for all 100 stages (14 KB)
│   └── icons/
│       └── app_icon.png           # 1024x1024 3D master game icon
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml    # AdMob App ID & Internet permissions
│       └── res/mipmap-*/          # Redesigned launcher & round icon densities
├── lib/
│   ├── data/
│   │   └── stages_data.dart       # 100 Stage definitions, milestone metadata & loaders
│   ├── models/
│   │   └── puzzle.dart            # Puzzle grid, solved word coordinates, and state models
│   ├── providers/
│   │   └── game_provider.dart     # Central ChangeNotifier managing game state & stats
│   ├── screens/
│   │   ├── splash_screen.dart     # Branded icon entrance, elastic scale & loading bar
│   │   ├── home_screen.dart       # 100-stage winding road map & floating action dock
│   │   └── game_screen.dart       # Board arena, dynamic word bank chips & top header
│   ├── services/
│   │   ├── ad_service.dart        # Official AdMob test SDK, pacing rules & rewarded modals
│   │   ├── puzzle_generator.dart  # 8-direction word placement & grid solver
│   │   ├── sound_service.dart     # Pitch-scaling letter notes & BGM manager
│   │   └── storage_service.dart   # SharedPreferences persistence (coins, hints, theme)
│   ├── widgets/
│   │   ├── word_grid.dart         # CustomPainter board, drag pulse & burst particles
│   │   ├── level_complete_dialog.dart # Star pop, progress sweep & 2X coins rewarded ad
│   │   └── pause_dialog.dart      # Day/Night theme switcher & sound controls
│   └── main.dart                  # App bootstrap, orientations & theme setup
└── pubspec.yaml                   # Dependencies & asset bundle declarations
```

---
*Created and maintained as the canonical technical and game design specification for Word Search.*
