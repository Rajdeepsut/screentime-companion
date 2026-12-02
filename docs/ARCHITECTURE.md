# Architecture

This document explains how the first Android milestone is put together, why the
native bridge looks the way it does, and where future features should plug in.

## 1. Scope

**In scope for this milestone**

- Check Android's special Usage access permission.
- Read locally stored app-usage statistics for a chosen time range.
- Aggregate them into a total, a per-app ranking, and seven daily totals.
- Render the result in a Flutter dashboard with honest labels.
- Keep everything on the device.

**Explicitly out of scope**

- Accounts, cloud sync, analytics, ads, or any network request.
- Local persistence between app launches.
- Reading notifications or messages.
- WhatsApp automation, scraping, or automatic replies.
- Sharing reports with anyone.
- iOS support.

The app code contains no networking, and the main/release manifest does not
declare `INTERNET`. Flutter's debug and profile manifests add that permission so
the development tool can hot-reload over ADB; the debug APK therefore carries it
without making requests. A release build omits it. This distinction is documented
honestly in [PRIVACY.md](PRIVACY.md#network-access).

## 2. System overview

```text
┌──────────────────────────────────────────────────────────────┐
│ Flutter                                                      │
│                                                              │
│  UsageGate ──► PermissionScreen / UsageDashboardScreen       │
│                     │                                        │
│                     ▼                                        │
│                 UsageController (ChangeNotifier)             │
│                     │  loads range + 7-day totals           │
│                     ▼                                        │
│  UsageStatsRepository (abstract contract)                    │
│                     │                                        │
│                     ▼                                        │
│  UsageStatsRepositoryImpl                                    │
│         MethodChannel(".../usage_stats")                     │
└─────────────────────┬────────────────────────────────────────┘
                      │  method calls + maps
┌─────────────────────▼────────────────────────────────────────┐
│ Kotlin (MainActivity + usage package)                        │
│                                                              │
│  UsageStatsChannel ──► single-thread executor                │
│         │                     │                              │
│         ▼                     ▼                              │
│  UsageAccess          UsageStatsReader                       │
│  (AppOpsManager)      (UsageStatsManager, PackageManager)    │
└──────────────────────────────────────────────────────────────┘
                      │
                      ▼
             Android system services
```

There is no backend. Android itself owns the raw usage history; the app requests
aggregates and keeps the resulting report in memory.

## 3. Layers and responsibilities

| Layer | Files | Responsibility |
| --- | --- | --- |
| App shell | `lib/main.dart`, `lib/app/screentime_companion_app.dart` | Builds the `MaterialApp`, applies the theme, injects the repository. |
| Presentation | `lib/features/usage_tracking/presentation/` | Permission onboarding, dashboard, full app list, charts, formatting, controller state. |
| Domain | `lib/features/usage_tracking/domain/` | Platform-free models (`UsageReport`, `AppUsageEntry`, `DailyUsage`, `UsageRange`), repository contract, exception type. |
| Data | `lib/features/usage_tracking/data/usage_stats_repository_impl.dart` | Serialises method calls, parses maps, converts platform errors into user-safe `UsageStatsException`s. |
| Native bridge | `android/.../usage/UsageStatsChannel.kt` | Validates arguments, checks permission, runs reads off the main thread, maps Kotlin data to Flutter maps. |
| Native access | `UsageAccess.kt` | Checks the `OPSTR_GET_USAGE_STATS` app-op with `AppOpsManager`. |
| Native query | `UsageStatsReader.kt` | Queries `UsageStatsManager`, resolves labels, aggregates by package and by local day. |
| Resources | `android/app/src/main/res/` | Adaptive icon, round icon, monochrome icon, dark launch screen. |

The domain layer has no Flutter imports beyond plain Dart types, so it can be
tested without a phone. The repository interface is the seam used by widget tests
to inject fake data.

## 4. Data flow

### Initial launch

1. `main.dart` runs `ScreenTimeCompanionApp`.
2. The app creates `UsageStatsRepositoryImpl` unless a test injects a fake.
3. `UsageGate` creates `UsageController` and calls `initialize()`.
4. The controller calls `hasUsageAccess()` over the channel.
5. If access is missing, `PermissionScreen` explains the permission and offers a
   button that opens Android's Usage access settings.
6. If access exists, the controller asks for the selected range's report and the
   last seven daily totals **in parallel**.
7. The dashboard renders the report, chart, metrics, and app list.

### Returning from Settings

`UsageGate` observes the app lifecycle. When the app becomes visible again it
calls `controller.refresh()`, which re-checks permission and reloads data. This
handles the common flow of leaving the app to grant access and coming back.

### Switching range

`selectRange()` clears the old report immediately, shows a loading state, and
requests the new window. In-flight requests are guarded by a monotonically
increasing request token, so a slow response for an old range can never overwrite
the newer selection.

### Pull-to-refresh

`RefreshIndicator` calls the same `refresh()` path. The previous report stays on
screen while fresh data loads, so the UI does not flash empty. If the refresh
fails, an inline banner appears above the existing data.

## 5. MethodChannel contract

Channel name:

```text
com.screentimecompanion.app/usage_stats
```

| Method | Arguments | Success value | Errors |
| --- | --- | --- | --- |
| `hasUsageAccess` | none | `true` / `false` | none expected |
| `openUsageAccessSettings` | none | `true` if Settings opened; `false` if even the fallback failed | none expected |
| `getUsageReport` | `startMillis`, `endMillis` (`Long`, epoch millis) | Map: `startMillis`, `endMillis`, `generatedAtMillis`, `totalUsageMillis`, `apps` | `INVALID_ARGUMENTS`, `PERMISSION_DENIED`, `UNAVAILABLE` |
| `getDailyTotals` | `days` (`Int`, 1–31, default 7) | List of maps: `startMillis`, `endMillis`, `usageMillis` | `INVALID_ARGUMENTS`, `PERMISSION_DENIED`, `UNAVAILABLE` |

Each app entry in `getUsageReport` contains:

```text
packageName    String
appName        String   (display label, with a package-name fallback)
usageMillis    Long
isSystemApp    Boolean
```

### Native validation

- `startMillis >= 0` and `endMillis > startMillis`.
- The requested span is at most 366 days.
- `days` is between 1 and 31.
- Permission is re-checked **inside the native handler** on every data request,
  not just in Dart. A revoked permission therefore returns `PERMISSION_DENIED`
  instead of leaking stale data.
- Invalid requests throw `IllegalArgumentException`, which is translated to
  `INVALID_ARGUMENTS`.

### Parsing rules on the Dart side

- Unknown or malformed list items are skipped instead of crashing the screen.
- Apps with zero or negative usage are dropped; the list is sorted descending by
  usage.
- If the native total is absent, Dart recomputes it from app entries.
- `PlatformException(PERMISSION_DENIED)` becomes a `UsageStatsException` with
  `permissionDenied: true`, which sends the user back to onboarding.
- `MissingPluginException` produces a clear "Android only" message, useful if
  the app is ever launched on desktop or web during development.

## 6. Permission model

`PACKAGE_USAGE_STATS` is a **protected, special app-op**. It cannot be requested
with the normal runtime-permission dialog.

`UsageAccess.kt` checks it with:

```kotlin
appOps.unsafeCheckOpNoThrow(
    AppOpsManager.OPSTR_GET_USAGE_STATS,
    Process.myUid(),
    packageName,
)
```

On Android 9 and below it uses the deprecated `checkOpNoThrow`; both compare the
result with `AppOpsManager.MODE_ALLOWED`. A declared permission in the manifest
does not grant access by itself — the user must switch it on in system Settings.

The app opens `Settings.ACTION_USAGE_ACCESS_SETTINGS` and falls back to
`Settings.ACTION_SETTINGS` if a manufacturer blocks the direct intent. The UI
also explains the manual path because OEM menu names vary.

## 7. Time model

All boundaries are computed in the phone's **local time zone** in Dart:

| Range | Start | End |
| --- | --- | --- |
| Today | local midnight today | now |
| Week | local midnight six days ago | now |
| Month | local midnight on day 1 of this month | now |

`UsageRange.periodAt(now)` is pure and unit-tested. The generated report stores
its exact `start` and `end`, so the UI never guesses what window the numbers
describe.

Daily totals are built natively using `java.util.Calendar` in the device's local
zone. The list is oldest-first and includes today as the last bar. The chart is
always "last seven local days", independent of the selected report range.

### Why local time?

Students think in terms of "today" and "this week". UTC boundaries would label
the wrong day for users in India, Europe, or the Americas. Android's usage buckets
are also reported relative to local day boundaries.

## 8. Aggregation

`UsageStatsReader.createSnapshot()`:

1. Validates the window.
2. Calls `UsageStatsManager.queryUsageStats(INTERVAL_DAILY, start, end)`.
3. Sums `totalTimeInForeground` per package across returned buckets.
4. Drops blank packages and non-positive durations.
5. Resolves the human-readable label and system-app flag through
   `PackageManager`, with a cache and package-name fallback.
6. Clamps each app's total to the requested window length.
7. Sorts descending by usage, then alphabetically by label.
8. Sums app totals into `totalUsageMillis`.

`createDailyTotals(days)` walks backwards from local midnight, queries each day
window, sums per-package values, and returns one record per day. Today ends at
"now" rather than at midnight.

### Package visibility

Android 11+ hides other installed apps unless the app declares package-visibility
rules. The manifest declares a `<queries>` intent for `MAIN`/`LAUNCHER`, which
lets the app resolve labels for normal launchable apps. It deliberately does
**not** request `QUERY_ALL_PACKAGES`. If a package cannot be resolved, the app
shows a readable fallback derived from its package name.

## 9. What the numbers mean

This is the most important architectural constraint in the project.

`totalTimeInForeground` is **not** a physical screen-on stopwatch. Android's
statistics are approximate and bucket-based, and multiple apps can accumulate
foreground time in the same wall-clock interval (for example, split-screen).
Summing per-app foreground time can therefore exceed the length of the selected
window. The reader clamps each app to the window but does not claim the sum is
wall-clock time.

Consequences:

- The UI always says **TOTAL APP USAGE**.
- The dashboard includes the "What this number is — and is not" note.
- The permission screen repeats the limitation.
- Reports are never described as exact screen-on time in documentation or code.
- The app does not try to "correct" the data with heuristics, because that would
  invent precision Android does not provide.

## 10. Threading and lifecycle

- All `UsageStatsManager` reads run on a dedicated single-thread executor named
  `usage-stats-reader`, keeping the platform main thread free.
- Results are posted back to the main `Handler` before completing the
  `MethodChannel.Result`.
- The executor is shut down in `UsageStatsChannel.dispose()`, called from
  `MainActivity.cleanUpFlutterEngine()`.
- The controller ignores stale responses with a request token and checks a
  `_disposed` flag before notifying listeners.
- The native side catches `SecurityException` (permission revoked mid-read),
  `IllegalArgumentException` (bad range), and general exceptions, returning
  stable error codes to Dart.

Using a one-shot `MethodChannel` rather than a streaming `EventChannel` is
deliberate: reports are requested on user action, not observed continuously.
Continuous monitoring would add battery cost and privacy surface without being
needed for this milestone.

## 11. UI architecture

- **`UsageGate`** decides between onboarding and dashboard based on
  `UsageAccessStatus`, owns the controller, and triggers refresh on resume.
- **`UsageController`** is a `ChangeNotifier` holding permission state, selected
  range, report, seven-day totals, busy state, and error message. It has no
  `BuildContext` and no widget code.
- **Dashboard** is stateless apart from receiving the controller; sections are
  small widgets under `presentation/widgets/`.
- **Search** lives in a separate `AppUsageScreen` pushed from the dashboard and
  filters the already-loaded app list locally.
- **Theme** lives in `lib/core/theme/app_theme.dart` and uses a deep navy
  background with violet/blue accents, generous spacing, rounded cards, and
  restrained glow.

The design intentionally avoids pulling in a state-management package for a
single feature. If the app grows to multiple features, the controller can be
lifted into a shared scope without changing the domain contract.

## 12. Error handling strategy

| Failure | User sees |
| --- | --- |
| Access never granted | Onboarding screen with explanation and Settings button |
| Access revoked while app is open | Onboarding again after refresh/resume |
| Android returns no data | Empty state for the range, with retry |
| Query fails | Error card with retry; existing data preserved where possible |
| Settings cannot open | Manual instructions in an exception message |
| App runs on non-Android platform | "Only available in the Android app" message |

The app never shows a raw stack trace or a silent blank screen.

## 13. Testing seams

`UsageStatsRepository` is the boundary that makes the UI testable. The fake in
`test/support/fake_usage_stats_repository.dart` implements it and lets widget
tests simulate:

- missing permission,
- granted permission with a report,
- navigation to the full app list and search.

`UsageController` accepts a `DateTime Function()` clock so range calculations can
be tested deterministically. `UsageRange.periodAt` is a pure function and has
unit tests for month and week boundaries.

Native code has no JVM unit tests yet; it is exercised through the app on a
device. That is a known gap.

## 14. Extension points for later phases

- **Persistence:** add a repository decorator or local data source; the domain
  contract can stay the same. A future SQLite table would store only aggregated
  daily/app totals, never raw events or message data.
- **Sharing:** add a report-export service behind an explicit owner-approval UI.
  Never auto-send.
- **WhatsApp companion:** would require a separate, carefully reviewed design
  using supported Android notification APIs and explicit owner consent. It must
  not scrape WhatsApp, read chats through accessibility services, or reply
  automatically. This milestone deliberately builds none of it.
- **iOS:** replace the data layer with a Screen Time / DeviceActivity
  implementation; the presentation and domain layers are platform-neutral.
- **Continuous updates:** an `EventChannel` or WorkManager job could refresh in
  the background, but only after a battery/privacy review.

## 15. Decision log

| Decision | Why |
| --- | --- |
| Flutter UI + Kotlin bridge | Cross-platform UI later, direct access to Android APIs now, no paid services. |
| `UsageStatsManager` only | Official Android API; no accessibility abuse or app scraping. |
| Sum foreground buckets per package | Best available per-app total from the public API; documented as approximate. |
| No database in phase 1 | Keeps the first milestone small and avoids storing sensitive data before a retention design exists. |
| No backend | Privacy, zero cost, offline operation. |
| No networking in app code; release manifest omits `INTERNET` | Makes the no-upload promise structural. Debug/profile builds carry Flutter's development-only `INTERNET` permission, which is documented rather than hidden. |
| Custom controller instead of a package | One feature, few states, fewer dependencies to audit. |
| Debug APK for now | Release signing and store policy work belong to a later release phase. |
