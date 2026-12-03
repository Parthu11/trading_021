# Testing

## Host checks

Run these from the repository root with Flutter 3.50.1 and Dart 3.14.0.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test test_driver
flutter analyze
flutter test
```

All 27 host tests passed on macOS 15.8.1 x86-64. They cover financial bounds and rounding, SQLite initialization and reopen, transaction rollback and concurrency, market isolation and live sorting, and complete widget paths. One test uses a 320 × 640 logical viewport with 1.8× text, keyboard insets, text contrast across the four screens and Android tap-target guidelines. The [acceptance matrix](ACCEPTANCE.md) maps each assignment scenario to evidence.

## Android integration and true restart

Run both commands with the same fresh test run ID and keep the app installed between them. The test uses its own SQLite file for each ID. The commands below use the emulator ID from the verified run.

```sh
device=emulator-5554
run="assignment_$(date +%s)"

flutter test --no-uninstall -d "$device" \\
  --dart-define=ACCEPTANCE_RUN_ID="$run" \\
  integration_test/assignment_test.dart

adb -s "$device" shell am force-stop com.trading021.trading_021

flutter test --no-uninstall -d "$device" \\
  --dart-define=ACCEPTANCE_RUN_ID="$run" \\
  --dart-define=VERIFY_RESTART=true \\
  integration_test/assignment_test.dart
```

Both runs passed on Android 17, API 37 x86-64. The final seed flow ran in PID 6407 and the restore flow ran in PID 6604. The restored fixture had Favorites ordered TCS then RELIANCE, Research containing RELIANCE, ₹4,86,100.00 in cash, two shares each of RELIANCE and TCS, and three orders. The test asserts exact stored values and checks the restored UI.

The required-only UI revision repeated both checks with run ID `required_20261203`. PID 7804 seeded the fixture and PID 8414 restored it after a force-stop. Both passed, with trading entered from Watchlists and Holdings.

The Market-entry revision repeated both checks with run ID `market_ticket_20261203`. PID 2874 opened TCS from Market and switched between Sell and Buy before committing the order. PID 3850 restored the fixture after a force-stop. Both passed.

For a manual check, create a second watchlist, make a buy and partial sale, and note the remaining quantity, cash and order IDs. Force-stop the app, reopen it from the launcher and compare the lists, ticket wallet and history.

## Profile mode

[Realtime performance](PERFORMANCE.md) has the reproducible driver command and all measured windows. The driver scrolls Watchlists, Market, Holdings and the ticket for at least 31 seconds per screen at each rate. Its test fixture includes all ten positions and makes a simulated trade at each rate.

Earlier profile runs sustained more than 60 ticks per second in Stress. The revalidation measured 46.24–61.24 ticks per second, with Watchlists below the 50-tick target. Its ticket windows timed submission through confirmation. Raster timing crossed the 60 Hz budget. A physical mobile device is required to confirm the final smoothness criterion on actual hardware.

## Clean checkout

A fresh local clone of application commit `c3001e3` passed `flutter pub get` and `flutter run --no-resident -d emulator-5554`. The app launched to Favorites. Using the Android keyboard, a manual order for two RELIANCE shares filled at ₹2,956.17 per share, for ₹5,912.34 total and an exact remaining balance of ₹4,94,087.66. The current README previews use a separate seeded fixture with the actual app widgets.

A fresh local clone of `fa523f9` passed the exact README command `flutter pub get && flutter run` on Flutter 3.50.1 stable and Dart 3.14.0. Selected iPhone 16 Pro at Flutter's device prompt. The app built and launched with three tabs and live quotes. The clone's tracked files stayed clean, including `pubspec.lock`.

## Platform notes

Android build, launch, integration testing and profiling ran through the locally configured SDK and emulator. `flutter run --no-resident --no-pub -d <ios-simulator-id>` built and launched the final scope on iPhone 16 Pro with iOS 18.6 and Xcode 16.4. Visual inspection confirmed the three tabs and live price updates on Market.
