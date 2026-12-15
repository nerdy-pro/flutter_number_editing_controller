# Number editing example

From the repository root, run the app in Chrome.

```sh
cd example
flutter pub get
flutter run -d chrome
```

Try the same amount in the Currency, Integer and Decimal tabs. Switch to
Prefix/Suffix to see how a fixed currency symbol works with editable digits.
The controllers and fields for each tab live in `lib/variants/`.

## Android

Use stable Flutter with the Android SDK and JDK 17 or 21. From `example/`,
run `flutter devices`, then replace `DEVICE_ID` with the Android device ID.

```sh
flutter pub get
flutter run -d DEVICE_ID
```

To build without a device, run `flutter build apk --debug`. The APK is at
`build/app/outputs/flutter-apk/app-debug.apk`.

### Flutter 3.19.0

The package still supports Flutter 3.19.0. Its Android plugin depends on
Groovy APIs removed in Gradle 9, so the example's default wrapper cannot
build with that SDK. With Flutter 3.19.0 and standalone Gradle 8.14.3 on
your path, run these commands from `example/` to build and install on
a connected device. Set `JAVA_HOME` to JDK 17 or 21.

```sh
flutter precache --android
flutter pub get
gradle -p android assembleDebug
adb -s DEVICE_ID install -r build/app/outputs/flutter-apk/app-debug.apk
```
