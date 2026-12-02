# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
semantic versioning once public releases begin.

## [0.1.0] — 2026-12-02

### Added

- Flutter Android app with a deep-navy/violet dark theme.
- First-run Usage access onboarding and Settings deep link.
- Kotlin `UsageStatsManager` bridge over a `MethodChannel`.
- Today, Week, and Month on-device usage reports.
- Headline total app usage, seven-day average, and app count.
- Real seven-day usage chart.
- Ranked app breakdown and searchable full app list.
- Pull-to-refresh, resume refresh, stale-request protection, and error states.
- Custom adaptive, round, and monochrome launcher icons.
- Dark launch screen.
- Automated unit and widget tests (13 passing, including a 360-wide layout check).
- Setup, architecture, privacy, testing, roadmap, and contribution docs.
- GitHub Actions CI for analyze, test, and debug APK builds.
- GitHub issue forms, pull-request template, security policy, and editor config.
- Real UI screenshots generated from the Flutter widgets with sample data.
- Reproducible screenshot generator under `tool/`.
- Downloadable `v0.1.0-alpha.1` debug APK release with per-ABI builds and
  SHA-256 checksums.

### Fixed

- Launch screen now references the adaptive icon as a drawable instead of
  decoding it through a bitmap on Android 8+.
- Bare text styles now inherit the app typeface instead of MaterialApp's root
  monospace error style.

### Known limitations

- Physical-device acceptance testing is pending.
- Usage statistics are approximate and can overlap in split-screen; the UI
  reports **TOTAL APP USAGE**, not exact screen-on time.
- No local database; reports live in memory for the current process.
- Android only.
- Debug and release APK builds succeed; the release manifest permission audit
  shows only `PACKAGE_USAGE_STATS` and AndroidX's internal receiver permission.
  Release signing is still the debug key, so the release APK is not distributable.
- No native unit tests yet.
- WhatsApp companion is not implemented.

### Security / privacy notes

- The main/release manifest requests only `PACKAGE_USAGE_STATS`.
- Flutter's debug/profile manifests add `INTERNET` for hot reload and DevTools;
  app code performs no network requests.
- App backup is disabled.
- No ads, analytics, accounts, or cloud services.
