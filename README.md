# Liquid Glass Lab

Flutter/Dart playground for the original [QWEA0 Liquid Glass Android](https://github.com/QWEA0/Liquid-Glass-Android) rendering engine.

## Architecture

- `lib/main.dart`: the complete application UI, navigation layout, controls, scene presets, and state are written in Flutter/Dart.
- `android/app/src/main/kotlin/.../MainActivity.kt`: a small platform bridge only. It registers the upstream `LiquidGlassView` as an Android PlatformView and forwards live parameter changes from Dart. It contains no application UI.
- `com.github.QWEA0:liquidglass:v2.0.11`: original upstream Android rendering engine, including its SDF refraction and optical effects.

The original engine is Android View based, so the native PlatformView bridge is required to display that exact implementation inside Flutter. Replacing the bridge with a Dart-only blur would no longer use the original SDF renderer.

## Build

Install Flutter stable and Android SDK, then run:

```bash
flutter pub get
flutter build apk --debug
```

The APK is written to `build/app/outputs/flutter-apk/app-debug.apk`.

GitHub Actions runs Dart analysis, Flutter tests, and builds the debug APK.
