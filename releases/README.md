# BlockBlast Mania - APK Releases

## v1.0.0 (build 1)

- File: `blockblast-mania-v1.0.0.apk`
- Size: ~52 MB
- Built with: Flutter 3.44.0 (stable), Dart 3.12.0
- Target: Android (universal APK, all ABIs)
- Signed with: **debug keystore** (since `key.properties` is not provided)
- Min SDK: as defined by Flutter (typically 21 / Android 5.0)
- Target SDK: 36

### Install on your phone

1. Transfer the `.apk` file to your phone (USB, email, Drive, etc.).
2. On the phone, tap the file. Android will ask to allow installation
   from unknown sources for your file manager / browser — allow it.
3. Tap **Install**.

> Note: This APK is debug-signed. Google Play does **not** accept
> debug-signed APKs. To publish on Play Store you must create a release
> keystore and configure `android/key.properties`. See `SETUP_GUIDE.md`
> in the repo root.

### What works in this build

- Game loop, scoring, blocks, board logic
- Local persistence (shared_preferences)
- Audio (audioplayers) — but the `assets/sounds/` folder ships empty,
  so no actual sound files play. Drop `.mp3` / `.wav` files there and rebuild.
- AdMob: uses Google **test ad units** until you set real IDs in
  `lib/core/config.dart` and `AndroidManifest.xml`.

### What needs further setup before Play Store release

- Real launcher icon (`assets/images/app_icon.png`) and splash logo —
  the current ones are programmatically generated 9-tile placeholders.
- Real AdMob app ID + ad unit IDs.
- Production signing keystore.
- Increment `versionCode` in `pubspec.yaml` for each upload.
