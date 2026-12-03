# 021 Trading App progress

AGENTS.md defines acceptance. IMPLEMENTATION_PLAN.md defines the nine milestone gates. The visual reference is the supplied flutter_trading_app_ui_showcase.png. This standalone repository was created beside the unrelated, dirty job-agent repository.

- [x] Phase 0 · Pass · Scaffold and baseline on installed stable SDK.
- [x] Phase 1 · Pass · Architecture, money and database.
- [x] Phase 2 · Pass · Market feed and screen.
- [x] Phase 3 · Pass · Persistent watchlists.
- [x] Phase 4 · Pass · Atomic market orders.
- [x] Phase 5 · Pass · Live holdings.
- [x] Phase 6 · Pass · End-to-end regression and restart.
- [x] Phase 7 · Profiled · Revalidation missed the Watchlists stress target and the emulator frame budget.
- [x] Phase 8 · Pass · Documentation, screenshots and clean checkout delivered.

## Acceptance gates

| Gate | Phase and planned evidence | Status |
| --- | --- | --- |
| Watchlist create, rename, delete, empty state, add from ten, duplicates within a list | 3, repository and widget tests | Pass |
| Ordered restore, reorder binding, durable removal, shared live quotes and no interruption when removed | 3, database reopen and widget tests | Pass |
| Correct watchlist and holding ticket prefills | 4–6, widget and integration tests | Both widget and Android device prefills pass. |
| Ten rows, tick direction, shared feed, rate change and disposal | 2, provider and widget tests | Pass |
| Navigation freshness, unrelated-row isolation and smooth scrolling at 50+ ticks/s | 2, 6–7, widget and profile tests | Freshness and isolation pass. Earlier profiles passed throughput. Watchlists and the frame budget missed their targets in the revalidation. |
| Live projection, invalid quantities, insufficient cash, oversell and exact fill | 4, domain, repository and widget tests | Pass |
| Exact wallet, cost basis, partial/full sale, capture, concurrency, rollback, history persistence | 4, repository, provider and database reopen tests | Pass, including Android process restart. |
| Live holdings, exact aggregates and dynamic sorting, tie-breaks, empty state and ten holdings | 5–7, unit, provider, widget and profile tests | Exact totals, ordering, isolation and full exit pass. Profile recorded live sort changes. |
| Process restart, small screen, text scale, keyboard and failure states | 6, device and widget tests | Pass |
| Clean checkout, README, CI and recording script | 8, clean checkout and documentation | Pass |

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

## Phase 7 evidence

- Added a per-tick directional arrow to accompany the local chart-color flash. Daily change remains independently signed. The widget test checks both directions and unrelated-row build isolation.
- Added a profile-only integration harness. It seeds ten holdings through the real ledger, measures each of the four screens for at least 31 seconds at both rates with scrolling, and submits a real simulated order in each run. It collects frame timings and observed ticks from the production feed.
- Android profile ran on the project-local host-GPU AVD. Its viewport was 900 × 1680 px at 420 dpi so each screen has content to scroll.
- The first profile pass captured four normal-rate windows, then its back-button finder matched both pages during a transition. The finder now targets the receipt app bar. The normal baseline showed Watchlists and Market over the raster budget. The second run uses a short fixed-color Market flash with a single expiration rebuild, live values without flashing on Watchlists and Ticket, and fewer row layers/clips. The analyzer and 25 host tests pass on those changes.

- Eight default-renderer profile windows captured 62.07–62.33 stress ticks per second. After measurement, the Android System UI ANR coincided with test teardown stalling. The harness now disposes its provider container before closing SQLite.
- The alternate-renderer repeat completed and exported all eight windows, sustaining 61.51–62.21 stress ticks per second. Both renderers exceeded the emulator raster frame budget during some work. The throughput gate passed. Smoothness on physical hardware remains unverified. Full frame data is summarized in [PERFORMANCE.md](docs/PERFORMANCE.md).
- Added the official Cupertino icon font for the Material stack's adaptive widgets after the profile APK tree shaker flagged the missing font. `flutter pub outdated` reports all direct and dev packages up to date. Final format check, analyzer and 25 host tests passed.
- Next action: create delivery documentation and verify a fresh checkout.

## Phase 8 evidence

- A fresh local clone of `c3001e3` passed `flutter pub get` and `flutter run --no-resident -d emulator-5554`. The emulator displayed the production Flutter app. Captured four real screens and verified a manually typed two-share order with exact wallet arithmetic.
- Final format check, `flutter analyze --no-pub` and 25 host tests passed. Repeated both Android integration runs on the final application source. PID 4968 seeded the database and PID 5150 restored it after a force-stop.
- README, [testing guide](docs/TESTING.md), [acceptance matrix](docs/ACCEPTANCE.md), [performance results](docs/PERFORMANCE.md), [recording script](docs/WALKTHROUGH.md) and the pinned CI workflow are ready. Local YAML parse and documentation link checks passed.
- Full Xcode and physical mobile hardware were unavailable for iOS execution and physical-device frame profiling. The emulator raster budget results are recorded.
- Owner delivery is to publish the local repository, record the walk-through, and submit the public URL and actual video by Friday, 4 December 2026.

## Specification revalidation · 1 December 2026

- Compared the repository copies of AGENTS.md and IMPLEMENTATION_PLAN.md with the supplied files using `cmp`. Each matched. App and delivery requirements were checked against the source and [acceptance matrix](docs/ACCEPTANCE.md).
- Matched the isolated SDK revision to the official stable Flutter 3.50.1 release with Dart 3.14.0. `flutter pub outdated` reported all direct and development dependencies current. `flutter doctor -v` confirmed the Android emulator and incomplete Xcode installation.
- Added the explicit immutable `StockDefinition` type and evidence for the exact ten seed prices, every picker option, lifecycle events, reduced motion, loading, text contrast, and an inline retry after an injected SQLite write failure. Formatting, analyzer and all 27 host tests passed.
- Repeated both Android integration passes. PID 6407 saved the fixture and PID 6604 restored it after a force-stop with exact cash, positions, watchlist order and order history.
- Updated the profile harness to include submit through confirmation in both ticket timing windows. The Android profile rerun completed.
- The first revalidation profile build installed and captured a Watchlists window, but severe emulator stalls reduced it to 3.86 normal ticks/s. During diagnosis macOS reported `CPU_Speed_Limit=25`. Restarted the project-local Android guest and reused the compiled APK after the host restarted.
- Rechecked format, analyzer and all 27 host tests after the host restart. The Android profile driver exported eight windows and passed its functional assertions. Watchlists averaged 46.24 Stress ticks/s. Market, Holdings and Ticket exceeded 50. The 60 Hz frame budget was missed in every window. [Performance results](docs/PERFORMANCE.md)
- Remaining verification requires a physical mobile device for smoothness and full Xcode for iOS execution. Publication, recording and submission remain owner deliverables.

## Android Studio device check · 1 December 2026

- Updated this checkout's ignored Android Studio settings from Flutter 3.47.8 to the project-local 3.50.1 and restarted its Flutter device service. Kept this project's Android run configuration on the project-local Android SDK.
- Flutter listed the running Android emulator and an iOS 18.6 simulator with Xcode 16.4. The Android debug APK rebuilt successfully. The emulator's ADB transport stayed visible, but shell calls timed out during the new deployment. Earlier Android launches and integration results are recorded above.
- Xcode stalled while its Interface Builder tools waited for the iOS simulator. The build targeted iPhone 16 Plus, which had shut down by the time the build was interrupted. The replacement iPhone 16 Pro simulator was booted and accepted a `simctl spawn` probe. An app launch on iOS is still open.

## UI reference pass · 3 December 2026

- Rechecked both supplied assignment documents against the repository copies. Confirmed Flutter 3.50.1, Dart 3.14.0 and the direct packages against Flutter's stable release manifest and pub.dev. Kept the existing SDK and dependency lockfile.
- Compared all four screens with the reference. Updated quote columns, watchlist grouping, navigation, ticket controls and holdings layout.
- Replaced full-row flashes with a 180 ms highlight and direction arrow at the last price. Added a separate Day change heading so it stays clear when the latest move and the day change have different signs.
- Kept order submission and inline validation visible when the ticket scrolls. Checked the 320 × 640 viewport at 1.8× text scale, keyboard insets, touch targets and contrast.
- The three-tab revision passed formatting, analyzer, all 27 host tests and seeded visual review. Android end-to-end ran in PID 5274 and the force-stop restore passed in PID 6703.
- At the owner's request, removed the optional Trade tab, optional Market-to-ticket shortcut, and mockup-only holdings filters. The required Watchlists and Holdings stock rows open the Buy/Sell ticket. Formatting, analyzer, all 27 host tests, and the seeded visual render passed on the revised scope. Regenerated all four previews.
- Android end-to-end and force-stop restore passed on the final scope. PID 7804 created the fixture and PID 8414 restored its exact cash, positions, watchlist order and history. Physical-device frame timing remains open.
- Rebuilt and launched the current revision on iPhone 16 Pro with iOS 18.6. Visually verified Watchlists, Market and Holdings in the bottom navigation.

## Reviewer run check · 3 December 2026

- Ran `flutter pub get && flutter run` from a fresh local clone of `fa523f9` and selected iPhone 16 Pro in Flutter's device prompt. The app launched and displayed live simulated quotes. No project-specific configuration or code generation was needed. Confirmed Flutter 3.50.1 and Dart 3.14.0 against the official stable release manifest.
- The source is committed locally. This checkout has no GitHub remote configured, so a public repository link remains a delivery item.

## Live Market ticket entry

- Rechecked the supplied AGENTS.md and implementation plan against the repository and acceptance matrix. Their copies match the supplied files. Enabled the Market-row ticket entry described in AGENTS.md §7 after the owner requested it. Watchlists, Market and Holdings are the three tabs.
- Formatting, static analysis and all 27 host tests passed. Each of the ten Market rows opened the matching live Buy/Sell ticket and returned to Market on Back. Rebuilt and launched on the iPhone 16 Pro simulator.
- Android acceptance passed after opening TCS from Market, selecting Sell and switching to Buy to place the order. PID 2874 created the fixture and PID 3850 restored the saved watchlists, wallet, holdings and history after a force-stop. Physical-device frame timing and public delivery remain open.
