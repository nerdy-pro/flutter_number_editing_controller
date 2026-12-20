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

## Browser playground

Run `flutter run -d chrome --dart-define=PLAYGROUND=true` from `example/`
to open the Integer tab with `123456789` already entered. Toggle
**Locale grouping** to compare the display while the stored number stays
the same.

The [hosted playground](https://nerdy-pro.github.io/flutter_number_editing_controller/)
uses the `Playground` workflow. For the first deployment, set **Settings →
Pages → Build and deployment → Source** to **GitHub Actions**. The workflow
deploys from `main` after a push and can also be run manually from `main`.
Pull requests build the web app without deploying it.

## Compare lakh and crore grouping

Open **Integer** and tap **Try 123456789**. With **en_IN** selected,
**Locale grouping** starts on and shows `12,34,56,789`. Turn it off to see
`123,456,789`. The stored number stays at `123456789`. Switch to **de** to
see `123.456.789` in either mode.

Tap **Clear**, then paste `abc`. The text stays visible and **Stored number**
shows `null`. Clear the field again to remove the text.

## Compare currency precision

In **Currency**, tap **Try 12.6789** and turn on **Currency precision**.
Turn off **Show symbol** to compare the digits alone. Switch between JPY
(`13`), USD (`12.68`) and KWD (`12.679`). The stored number stays
`12.6789` because changing currencies only reformats the amount.

Now clear the field and type `12.6789` with KWD selected. The field stores
`12.678` because typing discards digits beyond the currency's limit.
Turn off **Currency precision** to return to the English pattern's two-digit
limit. Run `flutter test` from `example/` to check the demo.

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
