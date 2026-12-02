# Testing

The first milestone is not finished when the code compiles. It is finished when
the automated checks pass **and** the app works on a physical Android phone.

Current status:

| Check | Status |
| --- | --- |
| `flutter analyze` | Passing |
| `flutter test` | 13 tests passing |
| `flutter build apk --debug` | Passing |
| Physical-device acceptance | **Not run yet** |

---

## 1. Automated checks

Run from the project folder:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Expected results:

- `flutter analyze` → `No issues found!`
- `flutter test` → `All tests passed!`
- `flutter build apk --debug` → `Built ... app-debug.apk`

### What the 13 tests cover

**Duration formatting** (`test/core/duration_formatter_test.dart`)

1. Zero and negative durations are handled safely.
2. A short non-zero visit shows `<1m`.
3. Minutes and hours are formatted correctly.
4. Totals never show `<1m`.
5. Total durations use compact hours and minutes.
6. Tight labels use a compact format.

**Range boundaries** (`test/features/usage_range_test.dart`)

7. Today starts at local midnight and ends now.
8. Week includes today plus the previous six calendar days.
9. Month starts on the first day of the current month.

**Widget flows** (`test/widget_test.dart`)

10. The app asks for Usage access when permission is missing.
11. Granting access moves to the dashboard and shows injected data.
12. The dashboard opens the full app list and filters it by search.
13. The dashboard and app list fit a 360-wide phone without overflow.

The fake repository in `test/support/fake_usage_stats_repository.dart` keeps
these tests independent of Android.

### What is not covered by automated tests

- Kotlin `UsageStatsReader` and `UsageStatsChannel`.
- `AppOpsManager` permission behaviour on real OEM builds.
- Real `UsageStatsManager` data shapes and delays.
- Layout at extreme font scaling or widths below 360 dp (360 dp is covered by a
  widget test).
- Chart rendering pixel-by-pixel.

Those are covered by the manual checklist below, with native tests planned for a
later milestone.

---

## 2. Physical-device acceptance checklist

Use a real Android phone. An emulator can help during development, but it does
not satisfy this milestone.

### Test information

| Field | Value |
| --- | --- |
| Date | |
| Tester | |
| Phone model | |
| Android version | |
| Build / commit | `0.1.0+1` (debug APK) |
| App ID | `com.screentimecompanion.app` |

### A. Install and first launch

- [ ] `adb devices` lists the phone as `device`.
- [ ] `adb install -r build\app\outputs\flutter-apk\app-debug.apk` succeeds.
- [ ] The launcher shows the custom ScreenTime Companion icon (not the default
      Flutter icon).
- [ ] Tapping the icon shows the dark navy launch screen briefly, then the app.
- [ ] The onboarding screen explains Usage access before asking for it.
- [ ] The app does not crash on first launch.

### B. Permission flow

- [ ] Tapping the Usage access button opens a system Settings page.
- [ ] ScreenTime Companion appears in the Usage access list.
- [ ] Granting access and returning to the app shows the dashboard without a
      manual restart.
- [ ] Revoking access and returning to the app shows onboarding again.
- [ ] Re-granting access and refreshing shows the dashboard again.
- [ ] Rotating the phone on the permission screen does not crash or lose the
      explanation.
- [ ] Pressing Back from Settings returns to the app safely.

### C. Dashboard data

- [ ] The headline label says **TOTAL APP USAGE**.
- [ ] The in-app honesty note is visible and readable.
- [ ] Today's total is non-negative and formatted as `Xh Ym` or `Ym`.
- [ ] The app count matches the number of entries shown.
- [ ] "Most used apps" is sorted from highest usage to lowest.
- [ ] Usage percentages look reasonable (0–100%).
- [ ] System apps are labelled or distinguished if shown.
- [ ] If data is temporarily empty, a clear empty state appears instead of a
      crash.

### D. Range switching

- [ ] **Today** shows today's local-midnight-to-now window.
- [ ] **Week** includes today plus the previous six local days.
- [ ] **Month** starts on day 1 of the current local month.
- [ ] Switching ranges shows a loading state and then the new data.
- [ ] Rapidly switching ranges never leaves a stale total under the wrong range
      label.
- [ ] The period label under the total matches the selected range.

### E. Seven-day chart

- [ ] Seven bars are visible, oldest to today.
- [ ] The last bar corresponds to today.
- [ ] Bar heights change when usage changes.
- [ ] Day labels fit without clipping on the test phone.
- [ ] The chart does not overflow when today's usage is zero.

### F. Full app list and search

- [ ] Tapping the apps section opens the full list.
- [ ] Every listed app has a readable name and duration.
- [ ] The search field filters by app name as you type.
- [ ] Clearing the search restores the full list.
- [ ] A search with no matches shows a friendly empty state.
- [ ] Back returns to the dashboard without losing the selected range.

### G. Refresh and lifecycle

- [ ] Pull-to-refresh completes and updates the "generated" time.
- [ ] Using another app for a minute, then returning, refreshes the dashboard.
- [ ] The app does not crash when backgrounded and restored.
- [ ] The app does not crash after the phone is locked and unlocked while the app
      is in the background.
- [ ] Airplane mode does not affect data loading (there is no network use).

### H. Permission loss

- [ ] Revoke Usage access while the app is open, then pull to refresh: the app
      returns to onboarding with a clear message, not a broken dashboard.
- [ ] Re-grant access and use retry: the dashboard recovers without reinstalling.
- [ ] An error banner or onboarding message contains no raw stack trace.

### I. Layout and accessibility

- [ ] Text is readable in dark mode (the app is dark-only by design).
- [ ] At system font scale 1.3, text does not overflow its cards or buttons.
- [ ] At system font scale 1.5 (if supported), critical labels remain usable.
- [ ] On a small phone (about 360 dp wide), the dashboard does not overflow.
- [ ] Landscape rotation does not crash; the scroll view remains usable.
- [ ] Buttons have large enough touch targets and visible focus/pressed states.
- [ ] Screen-reader labels exist for the refresh button and key icons (spot
      check with TalkBack if available).

### J. Privacy verification

- [ ] The app asked for Usage access only; no contacts, camera, microphone,
      storage, or location prompt appeared.
- [ ] Android Settings → Apps → ScreenTime Companion → Permissions shows no
      sensitive runtime permissions.
- [ ] The app works with Wi-Fi and mobile data turned off.
- [ ] There is no account, sign-in, ad, or analytics prompt.
- [ ] Inspect the debug APK's declared permissions (expected: `INTERNET` from
      Flutter's debug manifest plus `PACKAGE_USAGE_STATS`):

  ```powershell
  adb shell dumpsys package com.screentimecompanion.app |
    Select-String "android.permission"
  ```

  Confirm there is no contacts, SMS, location, camera, microphone, storage, or
  `QUERY_ALL_PACKAGES` permission. `INTERNET` here is development-only; see
  [PRIVACY.md](PRIVACY.md#network-access).

- [ ] Close the app. No report remains visible in the app switcher preview after
      reopening (the app reloads from Android).

### K. Install and uninstall

- [ ] Close and relaunch the app: it reloads data correctly.
- [ ] Reboot the phone, relaunch the app: permission and data still work.
- [ ] Uninstall the app; the launcher icon disappears and Android Settings no
      longer lists it under Usage access.
- [ ] Reinstall, grant access again, and confirm the dashboard works from a clean
      state.

---

## 3. Result recording

Copy this block into the testing notes or a GitHub issue after each run:

```text
Date:
Tester:
Phone:
Android version:
Build/commit:
Install method: adb / flutter run

A. Install and first launch:        PASS / FAIL
B. Permission flow:                 PASS / FAIL
C. Dashboard data:                  PASS / FAIL
D. Range switching:                 PASS / FAIL
E. Seven-day chart:                 PASS / FAIL
F. App list and search:             PASS / FAIL
G. Refresh and lifecycle:           PASS / FAIL
H. Permission loss:                 PASS / FAIL
I. Layout and accessibility:        PASS / FAIL
J. Privacy verification:            PASS / FAIL
K. Install and uninstall:           PASS / FAIL

Failures (screen, expected, actual):
Logs (adb logcat, no personal data):
Notes:
```

A single failed critical item (permission flow, data loading, crash, or privacy)
blocks the milestone.

---

## 4. Useful debugging commands

```powershell
# Is the phone connected?
adb devices

# Watch app logs while reproducing a bug
adb logcat | Select-String "screentimecompanion|UsageStatsChannel|flutter"

# Launch the installed app directly
adb shell am start -n com.screentimecompanion.app/.MainActivity

# Open the Usage access settings page
adb shell am start -a android.settings.USAGE_ACCESS_SETTINGS

# Check whether Usage access is granted
adb shell appops get com.screentimecompanion.app GET_USAGE_STATS

# Uninstall cleanly
adb uninstall com.screentimecompanion.app
```

When reporting a bug, include the phone model, Android version, exact steps,
expected result, actual result, and relevant logs. Do **not** attach personal
usage screenshots unless you are comfortable sharing them; redact app names if
needed.

---

## 5. Known limitations to retest later

These are accepted for the milestone, not hidden:

- Usage statistics are approximate, delayed, and can overlap in split-screen.
- No local database yet; reports reset when the app process ends.
- Android only; iOS is a later phase.
- Debug APK only; release signing and store packaging are not configured.
- No native unit tests yet.
- No WhatsApp integration by design.

See [ROADMAP.md](ROADMAP.md) for what comes next.
