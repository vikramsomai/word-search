# 🔑 Production Keystore & Google Play / AdMob Launch Guide

This document contains all critical credentials, certificate fingerprints, AdMob configurations, and commands required to build, sign, and publish **Word Search** (`com.stellorin.wordsearch.puzzle`) to the Google Play Store.

---

## 📌 App Identifiers

| Identifier | Value |
|---|---|
| **Package Name (Application ID)** | `com.stellorin.wordsearch.puzzle` |
| **Google Play URL (Live Store)** | `https://play.google.com/store/apps/details?id=com.stellorin.wordsearch.puzzle` |
| **Current Version** | `1.0.6` (Version Code: `7`) |
| **Target SDK** | Android 16 (API 36) |
| **Minimum SDK** | Android 7.0 (API 24) |

---

## 1. 🔐 Production Keystore Credentials

The release upload keystore is generated and stored directly inside the project repository:

| Property | Value |
|---|---|
| **Keystore File Path** | `android/app/upload-keystore.jks` |
| **Properties File** | `android/key.properties` |
| **Keystore Password** | `WordSearchKey2026!` |
| **Key Alias** | `upload` |
| **Key Password** | `WordSearchKey2026!` |
| **Store Type** | `PKCS12` (Industry Standard) |
| **Key Algorithm** | `2048-bit RSA` |
| **Validity** | Until **April 17, 2054** (10,000 days) |

### 📜 Certificate Fingerprints

These fingerprints are needed for **Google Play App Signing**, **Firebase**, and **Google Cloud Console**:

- **SHA-1 Fingerprint:**
  ```text
  6B:6F:64:D5:70:88:E2:72:BE:49:D7:91:47:F8:1E:EA:FF:B4:4D:17
  ```
- **SHA-256 Fingerprint:**
  ```text
  B8:0D:91:CD:99:2A:12:60:F9:C9:5B:55:B8:66:B7:F7:80:6D:F4:73:42:01:81:35:74:8C:5E:7A:BA:53:BD:D6
  ```

---

## 2. 💰 Google AdMob Configuration

Your production AdMob IDs have been wired directly into the app:

| Ad Unit | ID | Configured File |
|---|---|---|
| **AdMob App ID** | `ca-app-pub-1396109779371789~7201131220` | `android/app/src/main/AndroidManifest.xml` |
| **Banner Ad** | `ca-app-pub-1396109779371789/3461196766` | `lib/services/ad_service.dart` |
| **Interstitial Ad** | `ca-app-pub-1396109779371789/7660296228` | `lib/services/ad_service.dart` |
| **Rewarded Video Ad** | `ca-app-pub-1396109779371789/3721051216` | `lib/services/ad_service.dart` |

> [!NOTE]
> In debug mode (`flutter run`), the app automatically serves official Google Test Ads to protect your account from invalid traffic strikes. Production ads are automatically served when building in release mode (`flutter build appbundle --release`). To force production ads in debug, toggle `AdService.forceProductionAds = true;`.

---

## 3. 🚀 How to Build Release Artifacts

### A. Build Google Play Store App Bundle (.aab) - REQUIRED FOR PLAY STORE
Google Play Store requires `.aab` format for publishing:
```powershell
flutter build appbundle --release
```
The signed release bundle will be generated at:
```text
D:\flutter_build\word_search_game\app\outputs\bundle\release\app-release.aab
```

### B. Build Signed Release APK (.apk) - FOR DIRECT SIDELOADING / TESTING
If you want to test the release-signed APK directly on a phone:
```powershell
flutter build apk --release
```
The signed release APK will be generated at:
```text
D:\flutter_build\word_search_game\app\outputs\flutter-apk\app-release.apk
```

---

## 4. 📋 Google Play Store Publishing Checklist

### Step 1: Google Play Console App Setup
1. Log in to [Google Play Console](https://play.google.com/console).
2. Click **Create App**:
   - **App Name**: `Word Search` (or your custom title)
   - **Default Language**: English (United States)
   - **App or Game**: Game
   - **Category**: Word / Casual / Puzzle
   - **Free or Paid**: Free

### Step 2: Policy & App Content Declarations
Under **Monitor and improve > App content**:
- **Privacy Policy**: Provide a valid URL hosting your privacy policy (declaring Google AdMob AD_ID usage).
- **Ads**: Check **"Yes, my app contains ads"**.
- **App access**: Check **"All functionality is available without special access"**.
- **Content ratings**: Start questionnaire > Select **Game / Puzzle** (Results in PEGI 3 / Everyone).
- **Target audience**: Choose **13+ or 18+**.
- **Data safety**:
  - Does your app collect or share data?: **Yes**
  - Data types collected: **Device or other IDs** (Advertising ID for Google Mobile Ads).
  - Purpose: **Advertising or marketing, Analytics**.

### Step 3: Store Listing Graphics
Upload the required assets in **Grow > Store presence > Main store listing**:
- **App icon**: `512 x 512 px` (PNG with transparency)
- **Feature graphic**: `1024 x 500 px` (PNG or JPEG)
- **Phone screenshots**: Minimum 4 screenshots (e.g. 1080 x 2400 px) showing:
  - Daytime & Nighttime board themes
  - Word bank & drag selection
  - Combo streak multiplier banner
  - Stamps & Milestones collection dialog

### Step 4: Upload the Release Bundle
1. Go to **Release > Production** (or **Testing > Closed testing** if required for new accounts).
2. Create a new release.
3. Upload `app-release.aab`.
4. Enter release notes:
   ```text
   Initial Release of Word Search!
   - 100 handcrafted progressive puzzle stages.
   - Daylight Porcelain & Midnight Slate adaptive themes.
   - Daily puzzle challenges with spoiler-free share cards.
   - Dynamic combo streak multipliers and collectible stamps.
   - Offline-first smooth gameplay with soothing sound effects.
   ```
5. Review and roll out release to Production!

---

## 5. 🌐 AdMob `app-ads.txt` Setup

To maximize ad fill rate and prevent ad fraud, add your publisher ID to `app-ads.txt` on your developer website:

1. Create a plain text file named `app-ads.txt` with this content:
   ```text
   google.com, pub-1396109779371789, DIRECT, f08c47fec0942fa0
   ```
2. Upload this file to the root of your developer website:
   ```text
   https://yourdomain.com/app-ads.txt
   ```
3. Set your website URL under **Developer contact details** in Google Play Console. AdMob will crawl and verify it within 24 hours.
