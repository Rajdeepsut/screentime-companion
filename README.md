<p align="center">
  <img src="docs/images/app-icon.png" width="120" alt="ScreenTime Companion app icon" />
</p>

<h1 align="center">ScreenTime Companion</h1>

<p align="center">
  <strong>Know where your time goes. Keep the data on your phone.</strong>
</p>

<p align="center">
  A privacy-first Android screen-time tracker built with Flutter and Kotlin.
</p>

<p align="center">
  <a href="https://github.com/Rajdeepsut/screentime-companion/actions/workflows/ci.yml">
    <img src="https://github.com/Rajdeepsut/screentime-companion/actions/workflows/ci.yml/badge.svg" alt="CI status" />
  </a>
  <img src="https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white" alt="Flutter 3.50.1" />
  <img src="https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white" alt="Android 7.0+" />
  <img src="https://img.shields.io/badge/Kotlin-native%20bridge-7F52FF?logo=kotlin&logoColor=white" alt="Kotlin native bridge" />
  <img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="MIT License" />
  <img src="https://img.shields.io/badge/Privacy-on--device-4BE2B2" alt="Privacy: on-device" />
</p>

---

> **Project status — Milestone 1**
>
> The Android usage-tracking module is implemented and automated checks pass.
> Physical-device acceptance testing is still pending. The WhatsApp companion is
> intentionally **not started** until the local tracker has been verified on a
> real phone.

## Contents

- [Screens](#screens)
- [Download](#download)
- [Overview](#overview)
- [Highlights](#highlights)
- [Privacy by design](#privacy-by-design)
- [How it works](#how-it-works)
- [Tech stack](#tech-stack)
- [Project status](#project-status)
- [Getting started](#getting-started)
- [Quality checks](#quality-checks)
- [Project structure](#project-structure)
- [Documentation](#documentation)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [Security](#security)
- [License](#license)

## Screens

<p align="center">
  <img src="docs/images/dashboard.png" width="30%" alt="Dashboard showing total app usage for today" />
  &nbsp;
  <img src="docs/images/dashboard-insights.png" width="30%" alt="Seven-day usage chart and most used apps" />
  &nbsp;
  <img src="docs/images/permission.png" width="30%" alt="Usage access onboarding screen" />
</p>

<p align="center">
  <sub>Rendered from the real Flutter widgets with sample data. No personal usage history is shown.</sub>
</p>

## Download

<p align="center">
  <a href="https://github.com/Rajdeepsut/screentime-companion/releases/tag/v0.1.0-alpha.1">
    <img src="https://img.shields.io/badge/Download-debug%20APK-8B6CFF?style=for-the-badge&logo=android&logoColor=white" alt="Download the debug APK" />
  </a>
</p>

The first alpha is published as a **GitHub pre-release**. Download the build that
matches your phone:

| APK | Use it for |
| --- | --- |
| `arm64-v8a` | **Most modern phones** — start here |
| `armeabi-v7a` | Older 32-bit ARM phones |
| `x86_64` | Android emulators |

SHA-256 checksums are attached to the release. The build requires Android 7.0
(API 24) or newer.

> **Test build only.** The APK is debug-signed, not a Play Store release, and
> cannot be updated by a future production-signed build. Physical-device
> acceptance is still in progress, so expect rough edges. Usage data stays
> on-device.

Step-by-step install and permission help: [docs/SETUP.md](docs/SETUP.md).

## Overview

ScreenTime Companion turns Android's own app-usage statistics into a clear,
honest dashboard. It is built for people who want to understand their habits
without handing their data to an account, a cloud service, or an ad network.

This is the first milestone of a larger idea: letting someone share a small
screen-time summary **only when they explicitly approve it**, instead of trading
screenshots in chat. The Android tracker comes first. The WhatsApp companion is
deliberately gated behind a privacy review and a working local foundation.

> **Honest metric:** Android reports *foreground app usage*, not a perfect
> physical screen-on stopwatch. Split-screen apps can overlap, data can be
> delayed, and the total can exceed wall-clock time. The app labels the metric
> **TOTAL APP USAGE** and explains the limitation in the UI.

## Highlights

- **Today, Week, and Month** reports built from real Android usage data.
- **Seven-day chart** with a daily average, not a decorative placeholder.
- **Ranked app breakdown** and a searchable full app list.
- **Usage access onboarding** that explains the permission before opening
  Android Settings.
- **Pull-to-refresh**, resume-time permission checks, stale-request protection,
  and recoverable error states.
- **Premium dark interface** with a deep-navy palette, violet/blue accents,
  adaptive launcher icon, monochrome icon, and dark launch screen.
- **No account, no ads, no analytics, and no cloud dependency.**

## Privacy by design

| Question | Answer in this milestone |
| --- | --- |
| What is read? | App package names, display labels, system-app flags, and foreground usage durations from `UsageStatsManager`. |
| Where is it stored? | In memory while the app process is alive. No database yet. |
| Does it use the network? | No app code makes network requests. The release manifest omits `INTERNET`; Flutter adds it to debug/profile builds only for hot reload and DevTools. |
| Ads, analytics, accounts? | None. |
| Messages or contacts? | Never read. |
| Where are reports shared? | Nowhere yet. Future sharing will require explicit owner approval. |
| Which permission? | Android's special **Usage access** app-op (`PACKAGE_USAGE_STATS`), granted by the user in system Settings. |
| Backups? | Disabled with `android:allowBackup="false"`. |

Read the full [privacy model](docs/PRIVACY.md), including the rules for the
future WhatsApp companion.

## How it works

```text
Flutter UI
   │  UsageController selects a range
   ▼
UsageStatsRepository (domain contract)
   │
   ▼
UsageStatsRepositoryImpl
   │  MethodChannel "com.screentimecompanion.app/usage_stats"
   ▼
UsageStatsChannel (Kotlin)
   │  background executor
   ▼
UsageStatsReader → Android UsageStatsManager
```

The native layer re-checks Usage access before every data request, so a revoked
permission cannot be bypassed. All aggregation happens on-device. There is no
backend and no network layer.

More detail: [architecture notes](docs/ARCHITECTURE.md).

## Tech stack

| Layer | Technology |
| --- | --- |
| UI | Flutter 3.50.1, Dart 3.14, Material 3 |
| Native Android | Kotlin, `UsageStatsManager`, `AppOpsManager`, `PackageManager` |
| Bridge | Flutter `MethodChannel` |
| Testing | `flutter_test`, 13 unit and widget tests |
| CI | GitHub Actions: analyze, test, build debug APK |
| Build | Gradle 9.5, JDK 17, Android SDK 36 |
| Minimum device | Android 7.0 (API 24) |
| License | MIT |

## Project status

| Area | Status |
| --- | --- |
| Android usage tracking | Implemented; physical-device acceptance pending |
| CI (GitHub Actions) | Passing on `main` — analyze, test, debug APK |
| Automated tests | 13 passing |
| `flutter analyze` | Clean |
| Debug APK | Builds successfully; downloadable alpha in [Releases](https://github.com/Rajdeepsut/screentime-companion/releases) |
| Release manifest audit | `PACKAGE_USAGE_STATS` only; no `INTERNET`. Release APK is debug-signed and not distributable. |
| WhatsApp companion | Not started by design |
| iOS | Planned for a later phase |

The physical-device checklist is in [docs/TESTING.md](docs/TESTING.md). The
milestone is not closed until it passes on a real phone.

## Getting started

### Requirements

- Flutter **3.50.1+** with Dart **3.14+**
- JDK **17**
- Android SDK **36** and build-tools **36.0.0**
- Android phone running **Android 7.0 (API 24)+**
- USB debugging enabled for device testing

Android Studio is optional. VS Code plus the Flutter and Android command-line
tools are enough. See [docs/SETUP.md](docs/SETUP.md) for the full environment and
troubleshooting guide.

### Build and test

```powershell
cd "C:\Users\rajde\OneDrive\Desktop\AI VIDEO EDITOR\screentime-companion"
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

The debug APK is written to:

```text
build\app\outputs\flutter-apk\app-debug.apk
```

### Run on a phone

1. Enable **Developer options → USB debugging**.
2. Connect by USB, choose **File transfer**, and accept the debugging prompt.
3. Confirm the device is visible with `adb devices`.
4. Run `flutter run`, or install the APK with
   `adb install -r build\app\outputs\flutter-apk\app-debug.apk`.
5. In the app, open **Usage access**, enable it for ScreenTime Companion, and
   return to the dashboard.

Full walkthrough: [docs/SETUP.md](docs/SETUP.md).

## Quality checks

```powershell
flutter analyze   # static analysis
flutter test      # 13 unit and widget tests
flutter build apk --debug
```

CI runs the same checks on every push and pull request, then uploads the debug
APK as a workflow artifact (kept for 14 days). The documentation screenshots can
be regenerated from the real widgets:

```powershell
flutter test tool\generate_screenshots_test.dart --update-goldens
```

## Project structure

```text
screentime-companion/
├─ android/                  # Kotlin shell, manifest, resources, native bridge
│  └─ app/src/main/kotlin/com/screentimecompanion/app/
│     ├─ MainActivity.kt
│     └─ usage/
│        ├─ UsageAccess.kt
│        ├─ UsageStatsReader.kt
│        └─ UsageStatsChannel.kt
├─ lib/
│  ├─ app/                   # App widget and dependency wiring
│  ├─ core/                  # Theme, formatters, shared widgets
│  └─ features/usage_tracking/
│     ├─ domain/             # Models, repository contract, exceptions
│     ├─ data/               # MethodChannel repository
│     └─ presentation/       # Screens, controller, charts, widgets
├─ test/                     # Unit and widget tests
├─ tool/                     # Icon and screenshot generators
├─ docs/                     # Setup, architecture, privacy, testing, roadmap
└─ .github/                  # CI, issue forms, pull-request template
```

## Documentation

| Document | Purpose |
| --- | --- |
| [Setup](docs/SETUP.md) | Toolchain, environment, phone setup, troubleshooting |
| [Architecture](docs/ARCHITECTURE.md) | Layers, MethodChannel contract, aggregation, trade-offs |
| [Privacy](docs/PRIVACY.md) | Data inventory, permissions, sharing rules, WhatsApp guardrails |
| [Testing](docs/TESTING.md) | Automated checks and the physical-device acceptance checklist |
| [Roadmap](docs/ROADMAP.md) | Phases, exit criteria, and explicitly rejected features |
| [Contributing](CONTRIBUTING.md) | Workflow, code style, privacy review, PR checklist |
| [Code of Conduct](CODE_OF_CONDUCT.md) | Community expectations and enforcement |
| [Security](SECURITY.md) | Private vulnerability reporting |
| [Changelog](CHANGELOG.md) | Version history |

## Roadmap

| Phase | Status |
| --- | --- |
| Android usage tracking | Implemented; device acceptance pending |
| Local history and reliability | Planned |
| Owner-approved report builder | Planned |
| WhatsApp notification companion | Design gate; not started |
| Optional social features | Low priority |
| iOS support | Later |
| Release hardening | Later |

The roadmap includes non-negotiable rules: no scraping WhatsApp, no automatic
replies, no accessibility-service chat reading, and no secret access to another
person's report. See [docs/ROADMAP.md](docs/ROADMAP.md).

## Contributing

Contributions are welcome, especially accessibility, testing, and documentation
improvements. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and the
[Code of Conduct](CODE_OF_CONDUCT.md) before opening a pull request. Privacy
changes receive extra review.

## Security

Please report security or privacy issues privately through
[GitHub Security Advisories](https://github.com/Rajdeepsut/screentime-companion/security/advisories/new).
Do not include personal usage data in a public issue. See [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE) © 2026 ScreenTime Companion contributors.

Android, Google Play, and WhatsApp are trademarks of their respective owners.
This project is not affiliated with or endorsed by Google or WhatsApp.
