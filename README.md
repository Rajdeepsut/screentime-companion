<p align="center">
  <img src="docs/images/app-icon.png" width="132" alt="ScreenTime Companion app icon" />
</p>

<h1 align="center">ScreenTime Companion</h1>

<p align="center">
  A privacy-first Android screen-time tracker built with Flutter and Kotlin.
  No account, no cloud, no ads — your usage data stays on your phone.
</p>

<p align="center">
  <strong>Milestone 1 · Android usage tracking</strong><br />
  Code complete. Physical-device acceptance testing is still pending.
</p>

---

## Why this project exists

Students often compare screen time by sending screenshots to each other. That is
slow, easy to fake, and exposes more of a phone than necessary. ScreenTime
Companion is being built so that, eventually, the **phone owner** can approve a
small, honest usage report when a friend sends an `@ScreenTime` request on
WhatsApp.

That WhatsApp companion is **not built yet**. This first milestone does one job:
read Android's own app-usage statistics and present them clearly, locally, and
without overstating what the numbers mean.

## What works in this milestone

- A guided first-run screen that explains Android **Usage access** before asking
  for it.
- A premium dark dashboard with a deep-navy background and violet/blue accents.
- Reports for **Today**, **Week** (today plus the previous six local days), and
  **Month** (the current local month to now).
- A headline **TOTAL APP USAGE** metric with a seven-day average and app count.
- A real seven-day bar chart built from Android data.
- A ranked "Most used apps" breakdown and a searchable full app list.
- Pull-to-refresh, app-resume permission checks, loading states, and recoverable
  error states.
- A custom adaptive launcher icon, monochrome icon, and dark launch screen.

## Privacy at a glance

| Question | Answer in this milestone |
| --- | --- |
| What is read? | App package names, app labels, and foreground usage durations from Android's `UsageStatsManager`. |
| Where is it stored? | In memory on the phone while the app is running. No local database yet. |
| Does it use the internet? | No app code makes network requests. The release manifest omits `INTERNET`; Flutter adds it to debug/profile builds only for hot reload and DevTools. |
| Ads, analytics, or accounts? | None. |
| Does it read messages or contacts? | No. |
| Does it upload reports? | No. |
| Permission used? | Android's special **Usage access** app-op (`PACKAGE_USAGE_STATS`), granted by the user in system Settings. |

Read the full [privacy model](docs/PRIVACY.md).

## What "total app usage" means

Android's `UsageStatsManager` reports **foreground app usage**, not a perfect
physical screen-on stopwatch. The difference matters:

- Android data can be delayed or aggregated into buckets.
- Split-screen apps can each record foreground time at the same time, so the
  sum can exceed wall-clock time in a window.
- Some system surfaces and overlays are not attributed like normal apps.
- A freshly installed app may need a few minutes before data appears.

The dashboard says **TOTAL APP USAGE** and includes an in-app honesty note for
exactly this reason. It never claims to show exact physical screen-on time.
Details: [architecture notes](docs/ARCHITECTURE.md#9-what-the-numbers-mean).

## Requirements

- Windows 10/11, macOS, or Linux for development.
- Flutter **3.50.1** or newer (Dart **3.14** or newer).
- Temurin/OpenJDK **17**.
- Android SDK **36** with build-tools **36.0.0**.
- An Android phone running **Android 7.0 (API 24)** or newer.
- USB debugging enabled for physical-device testing.

Android Studio is optional. This project currently builds with VS Code plus the
Flutter and Android command-line tools. See [docs/SETUP.md](docs/SETUP.md) for
the exact environment used here.

## Quick start

Open a **fresh** PowerShell terminal in the project folder:

```powershell
cd "C:\Users\rajde\OneDrive\Desktop\AI VIDEO EDITOR\screentime-companion"
flutter --version
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

The debug APK is written to:

```text
build\app\outputs\flutter-apk\app-debug.apk
```

### Run it on a phone

1. On the phone, enable **Developer options** and **USB debugging**.
2. Connect the phone by USB and choose **File transfer** mode.
3. Accept the **Allow USB debugging?** prompt on the phone.
4. Confirm the computer can see it:

   ```powershell
   adb devices
   ```

   You should see the phone serial number followed by `device`. If it says
   `unauthorized`, unlock the phone and accept the prompt.

5. Install and launch:

   ```powershell
   flutter run
   ```

   Or install the already-built APK:

   ```powershell
   adb install -r build\app\outputs\flutter-apk\app-debug.apk
   ```

6. In the app, tap **Continue**, allow **Usage access** in Android Settings,
   then return to the app. The dashboard should load.

The full first-run walkthrough and troubleshooting table live in
[docs/SETUP.md](docs/SETUP.md).

## Project structure

```text
screentime-companion/
├─ android/                     # Kotlin shell, manifest, resources, native bridge
│  └─ app/src/main/kotlin/com/screentimecompanion/app/
│     ├─ MainActivity.kt
│     └─ usage/
│        ├─ UsageAccess.kt      # Checks the Usage access app-op
│        ├─ UsageStatsReader.kt # Queries and aggregates usage data
│        └─ UsageStatsChannel.kt# Flutter <-> Kotlin MethodChannel
├─ lib/
│  ├─ app/                      # App widget and dependency wiring
│  ├─ core/                     # Theme, formatters, shared widgets
│  └─ features/usage_tracking/
│     ├─ domain/                # Models, repository contract, exceptions
│     ├─ data/                  # MethodChannel repository implementation
│     └─ presentation/          # Screens, controller, charts, widgets
├─ test/                        # Unit and widget tests
├─ tool/                        # Optional icon-generation utility
└─ docs/                        # Setup, architecture, privacy, testing, roadmap
```

## How it works

```text
Flutter UI
   │  UsageController loads a range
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

There is no backend, no database, and no network layer in this milestone. The
native side checks the Usage access app-op on every request so a revoked
permission cannot be bypassed.

More detail: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Test status

| Check | Result |
| --- | --- |
| `flutter analyze` | Clean |
| `flutter test` | 13 tests passing |
| `flutter build apk --debug` | Successful after icon/splash changes |
| Release permission audit | `PACKAGE_USAGE_STATS` only (no `INTERNET`); release APK is debug-signed and not for distribution |
| Physical Android phone | **Not yet tested — required before Milestone 1 is closed** |
| WhatsApp companion | Not started by design |

The acceptance checklist is in [docs/TESTING.md](docs/TESTING.md). Do not start
the WhatsApp notification work until the usage tracker has passed on a real
phone.

## Documentation

| Document | Purpose |
| --- | --- |
| [docs/SETUP.md](docs/SETUP.md) | Toolchain, environment variables, phone setup, troubleshooting |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Layers, MethodChannel contract, data model, trade-offs |
| [docs/PRIVACY.md](docs/PRIVACY.md) | Data inventory, permissions, sharing rules, WhatsApp guardrails |
| [docs/TESTING.md](docs/TESTING.md) | Automated tests and physical-device acceptance checklist |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Phases, exit criteria, and explicitly rejected features |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Local workflow, privacy review, pull-request checklist |
| [CHANGELOG.md](CHANGELOG.md) | Version history |

## Roadmap in one line

Finish and verify Android usage tracking → add on-device history → design the
owner-approved WhatsApp notification companion → sharing and social features
only with explicit consent → iOS later.

See [docs/ROADMAP.md](docs/ROADMAP.md) for the guardrails and phase gates.

## Contributing

Contributions are welcome, especially accessibility, testing, and documentation
improvements. Please read [CONTRIBUTING.md](CONTRIBUTING.md) first. Privacy
changes receive extra review; features that secretly collect or expose another
person's data will not be accepted.

## License

[MIT](LICENSE) © 2026 ScreenTime Companion contributors.

Android, Google Play, and WhatsApp are trademarks of their respective owners.
This project is not affiliated with or endorsed by Google or WhatsApp.
