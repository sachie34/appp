# Android Toolchain & Emulator Setup (`edu.dyci`)

## 1. Prerequisites
- **Flutter SDK** `>= 3.19.0` (Dart `>= 3.3.0 < 4.0.0`) added to `PATH`
- **Android Studio** with:
  - Android SDK Platform (API 34 or API 35)
  - Android SDK Command-line Tools (latest)
  - Android SDK Build-Tools
  - Android Emulator + at least one AVD (e.g., Pixel 7 API 34)
- **JDK 17** (bundled with Android Studio)

Verify your environment before generating platform files:

```bash
flutter doctor -v
flutter doctor --android-licenses
```

## 2. Generate Android Platform Directory
Because this repository tracks the cross-platform Dart source, tests, and documentation cleanly, generate the Android runner folder locally on your machine from the repository root:

```bash
flutter create --platforms=android --org edu.dyci .
```

> **Note:** Check `pubspec.yaml` and `lib/main.dart` after running `flutter create` to confirm neither file was overwritten (`git status` / `git checkout -- pubspec.yaml lib/main.dart` if needed).

## 3. Ensure Release `INTERNET` Permission
Flutter's debug manifest includes `INTERNET` automatically for hot reload, **but release APKs require it in `android/app/src/main/AndroidManifest.xml`**.

Run the included PowerShell helper from the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\ensure_android_internet.ps1
```

Confirm `android/app/src/main/AndroidManifest.xml` contains:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## 4. Emulator & Physical Device Testing
- **Emulator:** Start your AVD from Android Studio Device Manager or `flutter emulators --launch <emulator_id>`, then run `flutter run`.
- **Physical Android Device:** Enable **Developer Options** and **USB Debugging**, connect via USB, confirm with `adb devices`, and run `flutter run`.
- **Offline Testing:** Toggle **Airplane Mode** on the emulator/device (or disable Wi-Fi and Mobile Data) to test Hive cache persistence across force-close and relaunch.
