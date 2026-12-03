# Word Search: Puzzle Game — Complete Application & Technical Report

**Package ID:** `com.stellorin.wordsearch.puzzle`  
**Current Version:** `1.0.5+6` (`versionName: 1.0.5`, `versionCode: 6`)  
**Platform:** Android (`minSdk: 24`, `targetSdk: 36`, `compileSdk: 36`) — 16 KB memory page size compliant  
**Framework:** Flutter 3.22.2 (Dart 3.4.3)  

---

## 1. Executive Summary

**Word Search: Puzzle Game** is an offline-first, 100-stage progressive word puzzle game built with Flutter, featuring adaptive **Daylight Porcelain** and **Midnight Slate** themes, dynamic combo streaks, toggleable Clue/Riddle mode, collectible milestone stamps, spoiler-free Daily Challenge share cards, Google AdMob monetization with user-friendly pacing, and lifecycle-safe audio management.

---

## 2. UI "Unslop" Audit & Craft Report

A full codebase UI audit was performed across all screens (`lib/screens/`) and dialogs/sheets (`lib/widgets/`) to eliminate generic AI-generated ("vibecoded") UI patterns and ensure consistent product craft.

### What Was Already Well-Crafted
- **Adaptive Dual Themes (`MidnightBackdrop`):** Crisp Daylight sky & hills paired with Midnight Slate navy & starfield, keeping surfaces calm and legible.
- **Custom Vector Coin Icon (`CoinIcon`):** Replaced raw `🪙` emojis in HUD pills and reward badges with a cohesive custom-drawn coin widget.
- **Responsive Word Grid (`WordGrid`):** Smooth 8-directional drag selection (horizontal, vertical, 45° diagonal) with highlight capsules, cell bounce animations, 24-particle celebration bursts, and hint pulse highlights.
- **Consistent Typography:** Paired `Fredoka` (display/headings/controls) and `Nunito` (body/helper copy) with clear visual hierarchy.

### AI Slop Tells Found & Fixed ("Unslop Pass")
| File | Slop Tell Found | Fix Applied |
|---|---|---|
| `lib/screens/splash_screen.dart` | Neon cyan halo `BoxShadow` & text `Shadow`, `✨` flanking subtitle, 3-color rainbow gradient progress bar, `🔤` fallback emoji, `'Ready!'` exclamation | Replaced with neutral elevation shadows, clean `'100 Puzzle Adventures'` subtitle, solid brand amber progress bar (`#FBBF24`), vector `Icons.grid_on_rounded` fallback, and `'Ready'` |
| `lib/screens/game_screen.dart` | Raw `🔥` emoji + `'COMBO xN!'` shouting text + orange glow/gradient in Combo Streak banner; exclamation marks in hint fallback dialog | Replaced with vector `Icons.local_fire_department_rounded`, `'Combo xN'`, clean solid `#E65100` surface with subtle dark elevation, and calm copy |
| `lib/widgets/daily_summary_dialog.dart` | Raw emojis (`📅`, `⏱️`, `🔥`, `💡`, `🪙`) in UI cards, generic `'Brilliant Performance!'` heading, uppercase `'WORD PATTERN (NO SPOILERS)'` | Replaced metric emojis with vector `Icon`s and `CoinIcon`, `'Daily Challenge Complete'` heading, and sentence-case `'Word Pattern (Spoiler-Free)'` (kept emojis only in plain-text WhatsApp/SMS share output) |
| `lib/widgets/extra_words_dialog.dart` | Raw `📖` emoji in header circle and exclamation mark in description | Replaced with `Icons.menu_book_rounded` and calm punctuation |
| `lib/widgets/coin_shop_dialog.dart` | Exclamation marks in reward description and coin status toast | Normalized to clean, period-terminated copy |
| `lib/widgets/level_complete_dialog.dart` | All-caps shouting labels with `!` (`'CHAPTER COMPLETE!'`, `'NEW STAMP UNLOCKED!'`, `'2X BONUS COINS CLAIMED!'`, `'ENTER ENDLESS MODE 🏆'`, `'NEXT STAGE ➔'`) | Converted to clean title/sentence case and replaced Unicode arrow/trophy emojis with `Icons.arrow_forward_rounded` / `Icons.emoji_events_rounded` |

---

## 3. Architecture & File Inventory

### Core App & State
- `lib/main.dart` — App entry point, `Provider` (`GameProvider`) setup, and `SoundService().initLifecycleObserver()` wiring.
- `lib/providers/game_provider.dart` — Central game state: stage/level progression (100 stages + Endless Mode), grid generation, word validation, combo streak timer & multiplier, hint consumption/fallback, extra words tracking, daily challenge streak, and coin economy.

### Screens (`lib/screens/`)
- `splash_screen.dart` — Animated brand intro and asset preload transition to `HomeScreen`.
- `home_screen.dart` — Chapter/stage map, Daily Challenge card, top HUD (Settings, Collectible Stamps, Coin Pill with `+` Coin Shop trigger), and "Jump to Current" navigation.
- `game_screen.dart` — Active puzzle arena with header bar, Clue/Riddle toggle, Combo Streak banner, `WordGrid`, Word Bank chips, Extra Words (`📖`) trigger, Hint (`💡`) button, and bottom `AnchoredBannerAdWidget`.

### Data & Models (`lib/data/`, `lib/models/`)
- `stages_data.dart` & `stage_catalog.dart` — 100 handcrafted progressive stages grouped into chapters.
- `books_data.dart` & `categories.dart` — Book chapters, themes, and category metadata.
- `word_clues.dart` — 1-line riddle clues and masked letter rendering for Clue/Riddle mode.
- `stamp_item.dart` & `word_entry.dart` — Collectible milestone/daily stamps catalog and placed word data model.

### Services (`lib/services/`)
- `puzzle_generator.dart` — Deterministic/seeded grid builder placing words across 8 directions with valid filler letters.
- `storage_service.dart` — Offline `SharedPreferences` persistence for progress, stars, coins, hints, extra words, stamps, daily streak, and theme/audio preferences.
- `sound_service.dart` — `WidgetsBindingObserver` lifecycle management (auto-pauses BGM on `paused`/`inactive`/`hidden`, resumes on `resumed` only if `isBgmEnabled`), audio focus (`gainTransientMayDuck` / ambient), pentatonic note scaling, and re-entrancy guards.
- `ad_service.dart` — Production-hardened AdMob service with automatic preloading, exponential backoff retry, double-tap protection, onboarding grace period (Stages 1–2), milestone protection (every 10th stage), frequency cap, and 45s cooldown.

### Key Widgets (`lib/widgets/`)
- `word_grid.dart` — CustomPainter + GestureDetector drag selection, solved capsules, hint pulse, and 24-particle burst.
- `level_complete_dialog.dart` — Seamless `Next Stage` progression (`stages 1–99` stay in `GameScreen`), chapter chest/stamp reveal, and optional 2X Rewarded Ad claim.
- `extra_words_dialog.dart` — Ad-free modal explaining bonus words and live progress toward coin rewards.
- `coin_shop_dialog.dart` & `get_coins_dialog.dart` — Optional Rewarded Ad (`+30 Coins`) with offline handling.
- `daily_summary_dialog.dart` — Spoiler-free daily matrix card with `share_plus` sharing and clipboard fallback.
- `stamps_dialog.dart`, `pause_dialog.dart`, `stage_select_sheet.dart`, `level_select_sheet.dart`, `anchored_banner_ad.dart`, `midnight_backdrop.dart`, `coin_icon.dart`, `postcard.dart`.

---

## 4. Monetization & AdMob Configuration

- **AdMob App ID (`AndroidManifest.xml`):** `ca-app-pub-1396109779371789~7201131220`
- **Banner Ad Unit:** `ca-app-pub-1396109779371789/3461196766`
- **Interstitial Ad Unit:** `ca-app-pub-1396109779371789/7660296228`
- **Rewarded Ad Unit:** `ca-app-pub-1396109779371789/3721051216`
- **Safety:** Automatically serves Google Test Ad IDs in debug mode and production IDs in `--release` builds (`kReleaseMode`).
- **No-Ad Zones:** `SplashScreen`, `HomeScreen`, active `WordGrid` drag area, and `ExtraWordsDialog`.

---

## 5. Android Build, Signing & Release Compliance

- **Package Name:** `com.stellorin.wordsearch.puzzle`
- **Keystore:** `android/app/upload-keystore.jks` (PKCS12, RSA-2048, valid until April 17, 2054; credentials documented in `KEYSTORE_README.md`).
- **16 KB Page Size Compliance:** Configured with **Gradle 8.11.1**, **AGP 8.7.3**, **NDK 27.0.12077973**, and `jniLibs.useLegacyPackaging = false`. Verified `BundleConfig.pb` (`bundletool 1.17.1`, `PAGE_ALIGNMENT_16K`).
- **Store Listing & ASO/AEO:** Complete title, short description, SEO/AEO full description, tags, graphic dimensions, and Data Safety answers documented in `PLAY_STORE_LISTING_SEO_AEO.md`.

---

## 6. Verification & Build Note

- **Static Analysis (`flutter analyze`):** Verified after all UI unslop edits.
- **Unit & Widget Tests (`flutter test`):** Verified across `test/sound_service_test.dart`, `test/game_provider_test.dart`, and `test/widget_test.dart`.
- **Important Release Note:** The `.aab` currently in `release_artifacts/app-release.aab` (`v1.0.5+6`) was built prior to the UI unslop edits above. Run `flutter build appbundle --release` (with `versionCode` bumped to `7` if `6` was already uploaded to Play Console) to include these UI polish updates in a new release bundle.
