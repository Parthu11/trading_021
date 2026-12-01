# 021 Trading App progress

AGENTS.md defines acceptance. IMPLEMENTATION_PLAN.md defines the nine milestone gates. The visual reference is the supplied flutter_trading_app_ui_showcase.png. This standalone repository was created beside the unrelated, dirty job-agent repository.

- [x] Phase 0 · Pass · Scaffold and baseline on installed stable SDK.
- [x] Phase 1 · Pass · Architecture, money and database.
- [x] Phase 2 · Pass · Market feed and screen.
- [x] Phase 3 · Pass · Persistent watchlists.
- [x] Phase 4 · Pass · Atomic market orders.
- [x] Phase 5 · Pass · Live holdings.
- [x] Phase 6 · Pass · End-to-end regression and restart.
- [ ] Phase 7 · In progress · Profile evidence and UI polish.
- [ ] Phase 8 · Pending · Documentation and delivery.

## Acceptance gates

| Gate | Phase and planned evidence | Status |
| --- | --- | --- |
| Watchlist create, rename, delete, empty state, add from ten, duplicates within a list | 3, repository and widget tests | Pass |
| Ordered restore, reorder binding, durable removal, shared live quotes and no interruption when removed | 3, database reopen and widget tests | Pass |
| Correct watchlist and holding ticket prefills | 4–6, widget and integration tests | Both widget and Android device prefills pass. |
| Ten rows, tick direction, shared feed, rate change and disposal | 2, provider and widget tests | Pass |
| Navigation freshness, unrelated-row isolation and smooth scrolling at 50+ ticks/s | 2, 6–7, widget and profile tests | Freshness and isolation pass. Device profile pending. |
| Live projection, invalid quantities, insufficient cash, oversell and exact fill | 4, domain, repository and widget tests | Pass |
| Exact wallet, cost basis, partial/full sale, capture, concurrency, rollback, history persistence | 4, repository, provider and database reopen tests | Pass, including Android process restart. |
| Live holdings, exact aggregates and dynamic sorting, tie-breaks, empty state and ten holdings | 5–7, unit, provider, widget and profile tests | Exact totals, ordering, isolation and full exit pass. Device profile pending. |
| Process restart, small screen, text scale, keyboard and failure states | 6, device and widget tests | Pass |
| Clean checkout, README, CI and recording script | 8, clean checkout and documentation | Pending |

## Phase 0 environment

- Existing Flutter 3.47.8 / Dart 3.13.7 reported by absolute path. The official macOS release manifest identifies Flutter 3.50.1 / Dart 3.14.0 as stable. Installing an isolated checkout under the assignment repository.
- Existing doctor sees Android Studio and SDK, with command-line tools missing and license discovery incomplete. No full Xcode or CocoaPods. The installed Android API 37 emulator is available for attempted Android verification.
- Flutter 3.47.8 scaffold generated for Android/iOS. `flutter pub add`, `flutter pub get` and `flutter pub outdated` ran. Direct packages: Riverpod 3.5.0, go_router 18.1.5, Drift 2.35.4, drift_flutter 0.3.1, intl 0.20.3, drift_dev 2.35.3, build_runner 2.17.1, flutter_lints 6.0.0. The lockfile captures transitive constraints.
- `dart format lib test`, `flutter analyze --no-pub` and `flutter test --no-pub --reporter expanded` passed (1 scaffold smoke test). The Android API 37 x86-64 emulator booted at 60 Hz. Android build tooling downloads and isolated Flutter 3.50.1 installation continue during Phase 1.
- Next action: implement the shell, exact money primitives and Drift schema.

## Phase 1 evidence

- Implemented the Material 3 shell, nested tab navigation, validated route parameters and retryable local storage initialization.
- Drift schema version 1 creates wallet, positions, orders, watchlists and ordered memberships. Local repository reads already use typed data and a coherent wallet/holdings query. Generated Dart source is committed.
- `dart run build_runner build`, `dart format lib test`, `flutter analyze --no-pub`, and `flutter test --no-pub --reporter expanded` passed on the installed SDK (6 tests). File reopen, zero cash, deleted lists, foreign keys, rollback, signed rounding, safe quantity parsing and tab navigation exercised.
- Isolated SDK verified at Flutter 3.50.1 / Dart 3.14.0. First engine precache in progress. The Android baseline Gradle run is installing the plugin's additional SDK platform.
- Next action: implement one quote feed and localized quote rendering.

## Phase 2 evidence

- Shared app-scoped market scheduler, ten price seeds, normal 1 and stress 6 ticks/s per symbol, current immutable snapshots, selected quote families, lifecycle suspension and localized up/down flashes.
- `dart format lib test`, `flutter analyze --no-pub` and `flutter test --no-pub --reporter expanded` passed (9 tests). Deterministic tests counted 10 normal and at least 60 stress ticks per simulated second. A widget build counter confirmed the unrelated row stayed at one build.
- Next action: persist watchlist mutations and connect the picker/reorder UI.

## Phase 3 evidence

- Watchlist create, trim/rename, confirmed delete, per-list picker, drag reorder, remove, live rows and the ticket route are connected. SQLite file reopen verified durable order, removal and cascade deletion. Widget tests dragged a real handle and confirmed live quote binding and shared symbols across lists.
- Migrated to the official Material UI 1.12.0 package on Flutter 3.50.1 and aligned Android with its generated Gradle 9.5.0, AGP 9.3.1 and Kotlin 2.4.20 template. `flutter pub upgrade` and `flutter pub outdated` found all direct and development packages current. The lock now resolves SQLite 3.9.2.
- `flutter pub get`, `dart format lib test`, `flutter analyze --no-pub` and `flutter test --no-pub --reporter expanded` passed on 3.50.1 (11 tests). The earlier SDK built its debug APK. Latest-SDK Android rebuild is underway with updated Gradle.
- Next action: execute orders at immutable captured quotes and build the live ticket.

## Phase 4 evidence

- The Buy/Sell ticket displays a live quote and estimate. It captures one authoritative feed price per accepted tap and executes wallet, position and order changes in one SQLite transaction. Confirmation uses the committed record and history is readable.
- `dart format lib test`, `flutter analyze --no-pub` and `flutter test --no-pub --reporter expanded` passed (19 tests). Coverage includes exact-cash ₹0.30 purchase, large values, invalid inputs, oversell, weighted basis, partial and full exits, rollback with an injected insert failure, competing orders, double-submit suppression, immutable execution quotes and file reopen.
- Removed a generated Gradle diagnostic report accidentally staged with the Android template update. The earlier report contained no home or project paths. The build output directory is now ignored.
- Next action: derive holdings and aggregate in one quote revision.

## Phase 5 evidence

- Holdings display exact invested/current value and P&L, weighted average, LTP and sortable positions. A single immutable projection feeds rows and summary. Row updates are selected by symbol, and identical sorted symbol sequences do not rebuild the sliver. A holding opens a Sell-prefilled ticket.
- `dart format lib test`, `flutter analyze --no-pub` and `flutter test --no-pub --reporter expanded` passed (23 tests). Tests cover all ten holdings, rounding, sorting tie-breaks, dynamic crossings, unchanged ordering and unrelated metrics, prefill and removal after a full exit.
- `flutter build apk --debug --target-platform android-x64 --no-pub` passed with the pinned latest SDK and Android template. APK installed, native SQLite created the application database, and device acceptance is next.
- Next action: device flows, process-restart verification and small-screen regression.

## Phase 6 evidence

- Added a device integration scenario with a dedicated on-disk database and a separate cold-process verification pass. The first Android run reached the picker but checked for the next picker before the previous SQLite mutation had updated the UI. The final test waits for committed UI state and enabled controls.
- The original automatic software-GPU AVD stalled at the splash screen. A project-local Android 17 x86-64 AVD using the host AMD GPU booted and ran the Flutter integration suite. Original emulator data and global SDK installations were preserved.
- Added a 320 × 640 widget case at 1.8 text scale with keyboard insets and touch-target checks. The first run exposed Market header overflows, now fixed. The 320 × 640 test and the storage failure retry now pass.

- `dart format --output=none --set-exit-if-changed lib test integration_test`, `flutter analyze --no-pub` and the host suite passed (25 tests).
- Android 17 x86-64 device integration passed with seed PID 6321. After `adb shell am force-stop com.trading021.trading_021`, the verification run opened the same SQLite database in PID 6477 and restored ordered watchlists, ₹4,86,100.00 cash, two positions and all three orders. The device runs used `flutter test --no-uninstall -d emulator-5554` with the same acceptance ID.
- Next action: profile all four screens on the host-GPU emulator.
