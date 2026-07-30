# Malware Monitor

An on-device Android companion to the `Diagnose-Popups.ps1` ADB toolkit. Finds and
helps remove apps that spawn ad / browser / fake-antivirus pop-ups — running
entirely on the phone, with the user's consent, no root and no PC required.

## Download

Grab the signed APK from the [Releases](../../releases/latest) page, enable
"install from unknown sources" on the target phone, and install it. Or build
from source (see below).

## Screenshots

| Scan results | Real-time monitor |
|---|---|
| ![Scan results](docs/screenshot-scan.png) | ![Real-time monitor](docs/screenshot-monitor.png) |

*Left: risk-scored scan (shown here on a clean device — no threats). Right: the
optional real-time pop-up monitor; "Start" stays disabled until both accesses
are granted.*

## What it does

### V1 — Scanner + risk list + consent uninstall
- Enumerates every third-party app (`PackageManager`, `QUERY_ALL_PACKAGES`).
- Scores each on the same signals as the ADB `-Sweep`:
  - **Ad-mediation SDKs** declared in the manifest (Fyber/BIGO/AppLovin/Vungle/ironSource/…) — the strongest signal
  - **Persistence perms** — draw-over-other-apps, boot autostart, foreground service
  - **Hidden launcher icon** (can't be found in the drawer) — a supporting signal
  - **Sideloaded** (installer not a known store) and install recency
- Shows a ranked list with reasons and a colored risk badge.
- **Uninstall** button fires the standard system uninstall dialog — the user
  confirms each removal. This surfaces hidden-icon apps that are otherwise
  impossible to find and remove from the launcher.

### V2 (optional) — Real-time pop-up monitor
- An `AccessibilityService` + `UsageStatsManager`, both user-granted in Settings.
- "Watch until first pop-up or cancel": tap **Start**, put the phone down; the
  first window that appears on its own is captured with its likely initiator
  (the app that was in the foreground just before it), then monitoring stops.

## Honest limitations (why this is not identical to the ADB script)
A normal app does **not** have shell privileges, so:
- It **cannot** read the system log (`ActivityTaskManager … from uid …`). The ADB
  `-Live` mode identifies the true caller uid; on-device we approximate the
  initiator via the foreground timeline (UsageStats). Good, not perfect.
- It **cannot** silently/batch uninstall. Each removal goes through the system
  confirmation dialog (this is by design and keeps it consent-based).
- It **cannot** read other apps' granted AppOps (e.g. overlay granted-state); it
  sees which apps *request* those permissions.

For the full-strength logcat monitor or silent cleanup you still use the ADB
toolkit from a PC (or provision this app as Device Owner via ADB — advanced).

## Building
This machine has the Android SDK but **no JDK/Gradle/Android Studio** yet, so:

1. Install **Android Studio** (bundles a JDK) — easiest.
2. `File > Open` this folder. Studio will sync Gradle and download dependencies.
3. Plug in the phone (USB debugging on) and press **Run**, or
   `Build > Build Bundle(s)/APK(s) > Build APK(s)` and install the APK.

Prefer the command line? Install **JDK 17** and **Gradle 8.7**, then:
```
gradle wrapper        # generates gradlew + wrapper jar (one time)
./gradlew assembleDebug
```
The debug APK lands in `app/build/outputs/apk/debug/`.

## Distribution
Sideload the APK onto phones you maintain. `QUERY_ALL_PACKAGES` is fine for a
self-distributed tool; it would need justification only for a Google Play listing.

## Config
Detection signatures live in `Detections.kt` — add ad-SDK fragments, trusted
stores, or persistence permissions there as new adware families show up.
