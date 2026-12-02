# Setup and first run

This guide is written for someone who has never built an Android app. Follow it
in order. Every command is for **PowerShell on Windows** unless stated otherwise.

> **Current status:** the toolchain below is already installed and configured on
> this computer. You only need the "phone" sections to test the app. The rest is
> useful if you move the project to another machine or need to repair the setup.

---

## 1. What is installed on this machine

| Tool | Version | Location |
| --- | --- | --- |
| Flutter | 3.50.1 (stable) | `C:\Users\rajde\flutter` |
| Dart | 3.14.0 | Bundled with Flutter |
| Java (Temurin JDK) | 17.0.21.1 | `C:\Users\rajde\jdk-17` |
| Android SDK | Platform 36, build-tools 36.0.0 | `C:\Users\rajde\dev\android-sdk` |
| Platform tools (`adb`) | Bundled with SDK | `C:\Users\rajde\dev\android-sdk\platform-tools` |
| Git | Installed | `C:\Program Files\Git` |

Android Studio is **not required** and is not installed. VS Code with the Flutter
and Dart extensions is enough. Android Studio is optional if you later want a
visual device manager, layout inspector, or profiler.

### Environment variables saved for your Windows user

These were written to the **User** environment (not the system environment):

```text
JAVA_HOME        = C:\Users\rajde\jdk-17
ANDROID_HOME     = C:\Users\rajde\dev\android-sdk
ANDROID_SDK_ROOT = C:\Users\rajde\dev\android-sdk
```

These folders were added to the User `Path`:

```text
C:\Users\rajde\flutter\bin
C:\Users\rajde\jdk-17\bin
C:\Users\rajde\dev\android-sdk\cmdline-tools\latest\bin
C:\Users\rajde\dev\android-sdk\platform-tools
```

Close and reopen every terminal after changing environment variables. A terminal
that was already open keeps its old copy of `Path`.

Check that a fresh terminal sees everything:

```powershell
flutter --version
java -version
adb version
flutter doctor -v
```

Expected: Flutter 3.50.1, Java 17, a working `adb`, and a green Android
toolchain. The only remaining `flutter doctor` warning should be about Visual
Studio, which is only needed for Windows desktop apps and can be ignored.

> **Duplicate-SDK note:** an older SDK copy may still exist at
> `C:\Users\rajde\AppData\Local\Android\Sdk`. The project, `ANDROID_HOME`, and
> `android/local.properties` all use `C:\Users\rajde\dev\android-sdk`. Do not mix
> them. If `flutter doctor` reports multiple `adb` binaries, remove the extra
> platform-tools folder from `Path` and keep only the SDK's own copy.

---

## 2. Set up the environment on a different Windows PC

Install Flutter, JDK 17, and the Android command-line tools, then run this once
in PowerShell. Adjust the three paths if you installed them somewhere else.

```powershell
$env:JAVA_HOME = "$env:USERPROFILE\jdk-17"
$env:ANDROID_HOME = "$env:USERPROFILE\dev\android-sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME

[Environment]::SetEnvironmentVariable("JAVA_HOME", $env:JAVA_HOME, "User")
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $env:ANDROID_HOME, "User")
[Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", $env:ANDROID_HOME, "User")

$entries = @(
  "$env:USERPROFILE\flutter\bin",
  "$env:JAVA_HOME\bin",
  "$env:ANDROID_HOME\cmdline-tools\latest\bin",
  "$env:ANDROID_HOME\platform-tools"
)
$parts = [Environment]::GetEnvironmentVariable("Path", "User") -split ";" |
  Where-Object { $_ -ne "" }
foreach ($entry in $entries) {
  if ($parts -notcontains $entry) { $parts += $entry }
}
[Environment]::SetEnvironmentVariable("Path", ($parts -join ";"), "User")
```

Then open a new terminal, accept the SDK licences, and install the required
packages:

```powershell
flutter doctor --android-licenses
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"
flutter doctor -v
```

If `sdkmanager` is not recognised, check that
`%ANDROID_HOME%\cmdline-tools\latest\bin` is on `Path` or call it with its full
path.

Project-specific SDK selection lives in `android/local.properties`:

```properties
sdk.dir=C:\\Users\\rajde\\dev\\android-sdk
```

That file is machine-specific and is not committed to Git.

---

## 3. Get the app running on the computer

Open a fresh terminal in the project folder:

```powershell
cd "C:\Users\rajde\OneDrive\Desktop\AI VIDEO EDITOR\screentime-companion"
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

What each command does:

| Command | Meaning |
| --- | --- |
| `flutter pub get` | Downloads the Dart packages listed in `pubspec.yaml`. |
| `flutter analyze` | Checks Dart code for errors and style problems. |
| `flutter test` | Runs the automated unit and widget tests. |
| `flutter build apk --debug` | Builds an installable debug Android package. |

The APK appears at:

```text
build\app\outputs\flutter-apk\app-debug.apk
```

A debug APK is for testing only. It is larger and slower than a release build and
must not be published to a store. Release signing is intentionally not configured
yet.

---

## 4. Prepare the Android phone

The app reads real Android usage data, so it must run on a phone or an emulator
with Google Play/usage services. A **physical phone is required** to close this
milestone.

1. Open **Settings → About phone**.
2. Tap **Build number** seven times. Enter your PIN if asked.
3. Go back to **Settings → System → Developer options**.
4. Turn on **USB debugging**.
5. Connect the phone to the computer with a USB cable that supports data (some
   charging-only cables do not).
6. On the phone, open the USB notification and choose **File transfer** or
   **USB transfer files**. On some phones this is under
   **Settings → Connected devices → USB**.
7. When **Allow USB debugging?** appears, tick **Always allow from this
   computer** and tap **Allow**.

Menu names differ slightly on Samsung, Xiaomi, OnePlus, Realme, and Oppo. Search
the phone's Settings for "USB debugging" if you cannot find it.

Check the connection:

```powershell
adb devices
```

Good output:

```text
List of devices attached
R58XXXXXXXX     device
```

Problem output:

| Output | Meaning | Fix |
| --- | --- | --- |
| No lines under the header | Computer cannot see the phone | Try another USB cable/port, switch USB mode to file transfer, install the OEM USB driver if needed. |
| `unauthorized` | The RSA prompt was not accepted | Unlock the phone, accept the prompt, or run `adb kill-server` then `adb devices` again. |
| `offline` | Temporary ADB state | Reconnect the cable and run `adb kill-server` followed by `adb start-server`. |

Then verify Flutter sees it:

```powershell
flutter devices
```

The phone should appear with an Android device ID.

---

## 5. Install and open the app

### Fast path: install the published alpha

If you only want to test the app and do not need to build it, download the APK
from the [latest pre-release](https://github.com/Rajdeepsut/screentime-companion/releases):

| Phone | APK |
| --- | --- |
| Most modern phones | `arm64-v8a` |
| Older 32-bit phones | `armeabi-v7a` |
| Emulator | `x86_64` |

Open the downloaded file on the phone and allow installs from your browser or
file manager when Android asks. The build is debug-signed and for testing only.

### Build and install from source

With the phone connected:

```powershell
cd "C:\Users\rajde\OneDrive\Desktop\AI VIDEO EDITOR\screentime-companion"
flutter run
```

`flutter run` builds, installs, and opens the app, and prints hot-reload commands
to the terminal. Press `q` to quit the session without uninstalling the app.

If you only want to install the APK you already built:

```powershell
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

Then open **ScreenTime Companion** from the phone's app drawer.

> If installation fails with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, an old copy
> was signed with a different key. Remove it with
> `adb uninstall com.screentimecompanion.app` and install again. Uninstalling
> deletes the app's local data; Android's own system usage history is separate.

---

## 6. Grant Usage access

Android does not treat Usage access like a normal camera or microphone
permission. It is a **special app access** setting, so the app cannot show a
standard permission pop-up. The app opens the correct Settings page for you.

1. Launch **ScreenTime Companion**.
2. Read the onboarding screen and tap **Continue** (or the button that opens
   Usage access).
3. In Android Settings, find **ScreenTime Companion** in the list.
4. Turn on **Allow usage tracking** / **Permit usage access**.
5. Press the system Back button to return to the app.
6. The dashboard should load. If the permission screen is still visible, tap
   **Try again** or reopen the app.

Where the setting lives on common phones:

| Brand | Path |
| --- | --- |
| Stock Android / Pixel | Settings → Apps → Special app access → Usage access |
| Samsung | Settings → Apps → ⋮ → Special access → Usage access |
| Xiaomi / Redmi / POCO | Settings → Privacy protection → Special permissions → Usage access (name varies by MIUI/HyperOS version) |
| OnePlus / Oppo / Realme | Settings → Apps → Special app access → Usage access |
| Vivo / iQOO | Settings → More settings → Permission manager → Usage access |

The in-app button uses `Settings.ACTION_USAGE_ACCESS_SETTINGS`, which opens the
right screen on most devices. If a manufacturer blocks that intent, the app
falls back to the main Settings screen; use the table above to finish manually.

### What the app can and cannot see

It receives aggregate Android usage data: which app packages were in the
foreground, for how long, and their display labels. It does **not** receive
message text, contacts, keystrokes, screen recordings, location, or the contents
of other apps. See [PRIVACY.md](PRIVACY.md).

### First data can be delayed

After granting access, usage data may be empty for a few minutes. Open a couple
of apps, use the phone normally for a minute, then pull down on the dashboard to
refresh. Android aggregates usage in buckets; brand-new installs also need a
little time before their own usage appears.

---

## 7. Explore the dashboard

1. Confirm the header says **TOTAL APP USAGE**, not "screen-on time".
2. Switch between **Today**, **Week**, and **Month** and watch the numbers and
   chart update.
3. Pull down to refresh.
4. Open **Most used apps** / **View all** and search for an app by name.
5. Press Home, open another app for a minute, return to ScreenTime Companion,
   and confirm the data refreshes when the app resumes.

Run the formal [acceptance checklist](TESTING.md#2-physical-device-acceptance-checklist)
before starting any new feature phase.

---

## 8. Troubleshooting

### `flutter` is not recognized

Environment variables are loaded when a terminal starts. Close **all** terminal
windows, open a new PowerShell, and try again. To inspect the saved value:

```powershell
[Environment]::GetEnvironmentVariable("Path", "User")
```

You can also call Flutter directly:

```powershell
C:\Users\rajde\flutter\bin\flutter.bat doctor -v
```

### `adb` is not recognized

Close and reopen the terminal. Check that
`C:\Users\rajde\dev\android-sdk\platform-tools` is on `Path`. Or call:

```powershell
C:\Users\rajde\dev\android-sdk\platform-tools\adb.exe devices
```

### `flutter doctor` shows a second Android SDK or multiple `adb` files

Remove the extra Android SDK's `platform-tools` folder from the User `Path`, and
make sure `ANDROID_HOME` and `sdk.dir` point to the same SDK. Do not delete an SDK
folder unless you are sure no other project uses it.

### The phone never appears in `adb devices`

- Use a data-capable USB cable and a direct USB port (not a hub).
- Change the USB mode on the phone to **File transfer**.
- Revoke USB debugging authorizations in Developer options, reconnect, and
  accept the prompt again.
- On Windows, install the phone manufacturer's USB driver.
- Try `adb kill-server`, then `adb start-server`, then `adb devices`.

### Build fails with a Java version error

The Android Gradle plugin for this project expects Java 17. Check:

```powershell
java -version
echo $env:JAVA_HOME
```

If needed, point Flutter at the correct JDK:

```powershell
flutter config --jdk-dir="C:\Users\rajde\jdk-17"
```

### Build fails with "SDK location not found"

Check `android/local.properties` contains a valid `sdk.dir`, and that
`ANDROID_HOME` points to the same folder. Recreate the file if it is missing:

```properties
sdk.dir=C:\\Users\\rajde\\dev\\android-sdk
```

### Gradle downloads take a long time on the first build

The first Android build downloads Gradle and dependencies and can take several
minutes. Later builds are much faster. This needs internet on the **development
computer** only; the installed app makes no internet requests. (Debug builds do
carry Flutter's development-only `INTERNET` permission for hot reload; the release
manifest omits it. See [PRIVACY.md](PRIVACY.md#network-access).)

### The dashboard is empty or stale

- Confirm Usage access is still on.
- Use some apps for a few minutes, then pull to refresh.
- Some manufacturers delay or restrict usage reporting under aggressive battery
  saving. Exempting the app from battery optimisation can help, but is not
  required on stock Android.
- Reboot the phone if Android's usage service appears stuck.

### The permission screen keeps coming back

Turn Usage access off and on again for ScreenTime Companion, return to the app,
and tap refresh. If it still fails, uninstall and reinstall the debug APK, then
grant access again. Please record the phone model and Android version in the
testing notes — OEM permission quirks are useful bug reports.

### I want to remove the app

```powershell
adb uninstall com.screentimecompanion.app
```

Or uninstall it from the phone's app settings. This removes the app and its
in-memory/local data. Android's system-wide usage history is managed by Android,
not by this app.

### Should I install Android Studio?

Only if you want a graphical device manager, emulator, profiler, or layout
inspector. It is not needed to build or test this project. If you install it, do
not let it download a second SDK; point it at
`C:\Users\rajde\dev\android-sdk`.

---

## 9. Commands cheat sheet

```powershell
# Project folder
cd "C:\Users\rajde\OneDrive\Desktop\AI VIDEO EDITOR\screentime-companion"

# Health checks
flutter doctor -v
flutter devices
adb devices

# Quality checks
flutter analyze
flutter test

# Build and install
flutter build apk --debug
adb install -r build\app\outputs\flutter-apk\app-debug.apk

# Run with logs and hot reload
flutter run

# Uninstall
adb uninstall com.screentimecompanion.app

# Regenerate launcher icons (optional, needs Pillow)
python -m pip install pillow
python tool/generate_app_icons.py
```

Next: [run the acceptance tests](TESTING.md) on the phone.
