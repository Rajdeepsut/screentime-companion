# Contributing

Thanks for helping improve ScreenTime Companion. This project deals with personal
usage data, so code quality and privacy review matter as much as features.

## Before you start

- Read [README.md](README.md), [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), and
  [docs/PRIVACY.md](docs/PRIVACY.md).
- Set up the toolchain with [docs/SETUP.md](docs/SETUP.md).
- Check for an existing issue before opening a new one.
- For large changes, open an issue or design note first. A pull request that
  adds notification access, networking, persistence, or sharing needs an explicit
  privacy discussion before implementation.

## Code of conduct

Be respectful, assume good faith, and critique ideas rather than people. Do not
publish another person's usage data, screenshots, messages, contacts, or device
identifiers in issues, pull requests, or commit messages. Redact personal
information from logs and screenshots.

All participants are expected to follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
Report unacceptable behaviour privately to the maintainer.

## Development workflow

```powershell
cd "C:\Users\rajde\OneDrive\Desktop\AI VIDEO EDITOR\screentime-companion"
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Run the app on a phone for any change that touches permissions, Kotlin, lifecycle,
or real usage data. Widget tests with a fake repository are not enough for native
behaviour.

CI runs `flutter analyze`, `flutter test`, and `flutter build apk --debug` on every
push and pull request. A pull request should not be merged with a red CI run.

### Branches and commits

- Branch from `main`: `feat/short-name`, `fix/short-name`, `docs/short-name`.
- Keep commits focused and buildable.
- Prefer imperative commit subjects, for example:
  - `feat: add month range to usage dashboard`
  - `fix: return to onboarding when usage access is revoked`
  - `docs: document debug-only INTERNET permission`
- Explain *why* in the body when the change is not obvious.
- Reference the issue number when one exists.

## Project conventions

### Dart / Flutter

- Follow `flutter_lints` and the existing feature-first structure.
- Format with `dart format .`.
- Keep domain models and repository contracts free of Flutter UI imports.
- Use the existing `AppColors`, `AppCard`, and typography tokens instead of
  one-off styling.
- Keep user-facing strings honest: say **app usage**, not exact screen-on time.
- Add tests for pure logic and widget state changes.
- Do not add a dependency without explaining what it replaces and reviewing its
  privacy/permissions impact.

### Kotlin / Android

- Keep the bridge minimal: validate arguments, check permission, run reads off
  the main thread, return stable error codes.
- Re-check Usage access on the native side for every data request.
- Never bypass `AppOpsManager` or prompt users to install helper apps.
- Do not add `QUERY_ALL_PACKAGES`, `INTERNET`, contacts, SMS, location, storage,
  accessibility, or notification permissions without a reviewed design.
- Use official Android APIs only.
- Update the MethodChannel contract in
  [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) when methods or payloads change.
- Native permission and data-path changes require a physical-device test note in
  the pull request.

### Documentation

- Update the README, privacy model, testing checklist, and roadmap when behaviour
  or scope changes.
- If the UI changes intentionally, regenerate the documentation screenshots:

  ```powershell
  flutter test tool\generate_screenshots_test.dart --update-goldens
  ```

- Keep commands copy-pasteable for PowerShell on Windows.
- Do not claim a feature is verified until it has been tested on a device.

## Privacy review checklist

Every pull request must answer these:

- [ ] Does it add a new permission? If yes, is it strictly necessary, and is it
      documented in [docs/PRIVACY.md](docs/PRIVACY.md)?
- [ ] Does it add networking, analytics, crash reporting, or an account system?
      If yes, stop and open a design discussion first. The current default is
      none.
- [ ] Does it read message text, contacts, notifications, or other app content?
      If yes, stop. The current milestone must not.
- [ ] Does it store usage data? If yes, what is retained, for how long, how is it
      deleted, and is it aggregated rather than raw?
- [ ] Could the change expose one person's data to another person without an
      explicit owner action?
- [ ] Are logs free of personal data?
- [ ] Does the UI still describe the metric honestly?

A change that fails these checks will not be merged, even if it works.

## Pull request checklist

- [ ] The change is focused and described clearly.
- [ ] `flutter analyze` is clean.
- [ ] `flutter test` passes.
- [ ] `flutter build apk --debug` succeeds.
- [ ] New logic has tests where practical.
- [ ] Native changes were tested on a physical device and the model/Android
      version are noted.
- [ ] Docs are updated.
- [ ] No generated build output, `local.properties`, keystore, `.idea`, or
      personal data is committed.
- [ ] The privacy checklist above is answered.

## Reporting bugs

Include:

- Phone model and Android version.
- App version/commit and whether it was a debug or release build.
- Exact steps, expected result, and actual result.
- Relevant `adb logcat` lines with personal data removed.
- A screenshot only if it contains no personal usage details, or redact it.

Security or privacy issues should be reported privately according to
[SECURITY.md](SECURITY.md), not posted publicly with exploit details.

## License

By contributing, you agree that your contributions are licensed under the
project's [MIT License](LICENSE).
