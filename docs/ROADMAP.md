# Roadmap

This roadmap is deliberately gated. A phase starts only when the previous phase's
exit criteria are met. The WhatsApp companion does not begin until local Android
usage tracking has passed on a real phone.

---

## Phase 0 — Toolchain and project skeleton

**Status: complete**

- Flutter 3.50.1, Dart 3.14, JDK 17, Android SDK 36 installed.
- VS Code + command-line workflow documented.
- Persistent user environment variables configured.
- Project created with app ID `com.screentimecompanion.app`, min SDK 24.

**Exit criteria:** `flutter doctor -v` shows a healthy Android toolchain and a
debug APK builds.

---

## Phase 1 — Brand and UI shell

**Status: complete**

- Deep-navy/violet premium dark theme.
- Custom adaptive launcher icon, round icon, monochrome icon, dark splash.
- Onboarding, dashboard layout, cards, typography, and motion-safe widgets.

**Exit criteria:** static UI builds, is legible on small screens, and contains no
placeholder Flutter branding.

---

## Phase 2 — Android usage tracking

**Status: code complete; physical-device acceptance pending**

- `UsageStatsManager` bridge over `MethodChannel`.
- Usage access app-op check and Settings deep link.
- Today / Week / Month reports.
- Seven-day chart, total, average, app ranking, searchable app list.
- Pull-to-refresh, resume refresh, stale-request protection.
- 12 automated tests, clean analyzer, successful debug build.

**Exit criteria (all required):**

- [ ] Every critical item in
      [TESTING.md](TESTING.md#2-physical-device-acceptance-checklist) passes on a
      real Android phone.
- [ ] Usage access can be granted, revoked, and re-granted without reinstalling.
- [ ] Totals and rankings are spot-checked against Android's Digital Wellbeing
      or app info, allowing for documented approximation differences.
- [ ] No crash after backgrounding, locking the phone, rotating, or relaunching.
- [ ] Privacy verification confirms no sensitive permissions and no network
      dependency in app code.
- [ ] Setup and testing docs reflect the tested device and any OEM quirks.

**Do not start Phase 3 or the WhatsApp companion before these pass.**

---

## Phase 3 — Local history and reliability

**Status: not started**

Goal: make the app useful across days without adding a cloud.

Candidates:

- Optional on-device SQLite (or equivalent) storage for **aggregated daily and
  per-app totals only** — never raw events, messages, or contacts.
- Retention limit with a visible setting (for example, 30 or 90 days).
- Delete-all-data action and a clear explanation of what Android still retains.
- Trend comparisons (today vs. seven-day average, week over week).
- Native unit tests for `UsageStatsReader` and error mapping.
- Better handling of missing labels, work profiles, and OEM permission quirks.
- Performance and battery review.

**Exit criteria:** persistence survives process death and reboot; deleting data
actually removes it; no sensitive data is stored; migration tests pass.

> Persistence is not automatically desirable. If Android's own ranges are enough,
> prefer storing nothing. Add storage only for a feature that genuinely needs it.

---

## Phase 4 — Owner-approved report builder

**Status: not started**

Goal: let the owner prepare a small, honest summary **before** any sharing
integration exists.

- Choose a range and preview exactly what will be included.
- Default to minimal content: total usage plus optional top apps.
- Toggle details explicitly; show a plain-language warning about what each
  detail reveals.
- Redact app names optionally.
- Generate a human-readable summary and an image/PDF only if needed.
- Use Android's share sheet so the owner chooses the destination.
- No automatic sending, no contact access, no background upload.

**Exit criteria:** the owner can see, edit, cancel, and share a report; nothing is
shared without a deliberate tap; tests prove cancellation exports nothing.

---

## Phase 5 — WhatsApp notification companion

**Status: not started — design gate required**

Goal: detect an `@ScreenTime` request in a WhatsApp notification and prepare a
report for the owner to approve.

**Non-negotiable rules**

- Owner approves every report. A friend's request is not consent.
- Never reply automatically.
- No unofficial WhatsApp automation, scraping, modified clients, or bots.
- No reading chats through accessibility services.
- No collection of message contents or contacts.
- No secret access to another person's report.
- On-device processing only.

**Design gate**

Before writing code, publish a short design document answering:

1. Can the feature work without Notification access, for example by letting the
   owner tap a "prepare report" action manually?
2. If notification access is used, can matching happen in memory and be discarded
   immediately, with no logging or storage of WhatsApp text?
3. How is the listener restricted to the intended notification source, and how
   are unrelated notifications ignored?
4. What exactly does the owner see before approving, and how do they revoke the
   feature?
5. What happens when WhatsApp changes its notification format?

**Exit criteria:** design reviewed against [PRIVACY.md](PRIVACY.md); owner
approval flow tested; manual fallback works; no message data persisted; no auto
replies; documented behavior when permission is denied.

---

## Phase 6 — Optional social features

**Status: not started; low priority**

Only if they can be built without pressure, surveillance, or data leaks.

Possible:

- Owner-initiated share to a friend or group.
- Clear expiry and "what the recipient sees" preview.
- No public leaderboard by default.
- No ranking that exposes another person's app list.
- No streak shaming or notifications that pressure sharing.

**Exit criteria:** a privacy review, abuse-case review, and an easy way to leave
and delete shared data.

---

## Phase 7 — iOS

**Status: not started**

- Replace the data layer with Apple's Screen Time / `DeviceActivity` APIs.
- Family Controls entitlement if required by the chosen API.
- Keep the Flutter presentation and domain layers where practical.
- Repeat the permission, accuracy, and privacy work for iOS; do not assume
  Android semantics carry over.

**Exit criteria:** same honesty standards as Android; no unsupported private
APIs; App Store policy review.

---

## Phase 8 — Release hardening

**Status: not started**

- Private upload keystore and release signing (never commit it).
- Release build verified to have no `INTERNET` permission and no debug tooling.
- ProGuard/R8 rules and APK size review.
- Accessibility audit, localization, and small-screen testing.
- Crash reporting only if it can be opt-in and privacy-preserving; default is
  none.
- Store listing, privacy policy, data-safety declaration.
- CI for analyze, tests, and build.
- Versioning and changelog discipline.

**Exit criteria:** signed release, privacy policy published, store data-safety
answers match the actual manifest, and a physical-device regression pass.

---

## Explicitly rejected

These will not be added, regardless of shortcuts they offer:

- Spying on another student's phone or reports.
- Automatic WhatsApp replies or message sending without the owner's action.
- WhatsApp scraping, unofficial APIs, modified clients, or bots.
- Reading chats through accessibility services.
- Hidden background uploads, analytics, or ad tracking.
- Selling, renting, or brokering usage data.
- Fake or editable usage numbers presented as real.
- Parental or school surveillance without the device owner's informed consent.
- Bypassing Android permission screens or app-op checks.

---

## Success measures

- A new user understands within one screen that the number is **app usage**, not
  exact screen-on time.
- The app works fully offline.
- No report leaves the phone without a deliberate owner action.
- A report can be prepared and approved in under 30 seconds when the feature
  exists.
- No privacy regression survives review just because it is convenient.
