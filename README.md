# 021 Trading App

An offline Flutter trading simulator for ten Indian stocks. It uses generated quotes, an on-device cash wallet and simulated market orders.

## Run

Use Flutter 3.50.1 with its bundled Dart 3.14.0 and a configured mobile device or emulator. The Android target supports API 24 and above. The iOS target starts at iOS 15.

```sh
flutter pub get && flutter run
```

In Android Studio, set **Settings → Languages & Frameworks → Flutter → Flutter SDK path** to your Flutter 3.50.1 installation. If you installed the SDK inside this checkout, select the `.flutter-sdk` directory. Start a mobile emulator or simulator, then select it from the Flutter device menu beside `main.dart`. If the menu still shows an old device list after the SDK change, use **Restart Flutter Daemon** in that menu.

Drift's generated source and the application lockfile are checked in. The app creates its SQLite file on first launch. Android was built and exercised on API 37. Flutter discovered an iOS 18.6 simulator with Xcode 16.4. The iOS app launch remains unverified.

## Features

- **Watchlists** create, rename and delete lists. Add from the ten available stocks, drag to reorder, remove entries and tap a row to trade. List names, membership and order survive restart.
- **Market** streams ten stocks from a shared simulation. A brief highlight beside the last price shows the latest tick. The separate Day change column measures movement from the simulated previous close. The rate menu offers Normal at about one tick per stock per second and Stress at about six.
- **Buy and Sell** open from a stock row in Watchlists, Market or Holdings. The ticket shows a live price and estimated value. The app checks cash or held shares at submission, commits the market order, then shows the exact fill and cash balance. Order history is available from the app bar.
- **Holdings** show quantity, weighted average cost, LTP, current value and unrealized gain or loss. Filter to gainers or losers and sort by P&L, symbol or current value. The summary covers the full portfolio and uses the same quote snapshot as the rows and filter counts. A holding opens its ticket on Sell.

The catalogue contains RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL and AXISBANK. A new installation starts with ₹5,00,000.00, an empty Favorites list and no positions or orders. List selection, rate, sort and simulated quote state start from their defaults on a fresh launch.

## App previews

Rendered from the app with sample watchlists and simulated positions.

<p>
  <img src="docs/screenshots/watchlists.png" alt="Saved watchlist with live quotes and drag handles" width="200">
  <img src="docs/screenshots/market.png" alt="Ten market quotes with separate last price and day change columns" width="200">
  <img src="docs/screenshots/ticket.png" alt="Buy ticket with an estimated order value and a fixed submit button" width="200">
  <img src="docs/screenshots/holdings.png" alt="Live holdings with invested value and unrealized P&L" width="200">
</p>

## Architecture

```mermaid
flowchart LR
    Feed[Simulated market scheduler] --> Revision[Immutable quote revision]
    Revision --> Rows[Market and watchlist quote selectors]
    Revision --> Ticket[Live ticket estimate]
    Revision --> Portfolio[Portfolio projection]
    Feed --> Submit[Capture latest price at submission]
    Ticket --> Submit
    Submit --> Trade[Transactional trade repository]
    Trade --> DB[(SQLite)]
    DB --> History[Confirmation and order history]
    DB --> Lists[Watchlist repository]
    DB --> Portfolio
    Portfolio --> Holdings[Holdings rows, sort and totals]
```

- `lib/app` owns the Riverpod scope, storage gate, themed shell and go_router navigation. Feature folders put presentation, domain and SQLite adapters next to their respective concerns.
- A single scheduler updates immutable quotes in stock order. Per-symbol selection, stable row keys and local flashes keep ticks confined to their consumers. The scheduler pauses in the background. Trading reads the same feed directly at submit time.
- A wallet-and-position query feeds a coherent account snapshot. Holdings derives its ordered symbol IDs, row metrics and summary together. An unchanged symbol order leaves the sliver in place.
- Prices, fills, cash and total cost basis are integer paise. INR formatting separates the integer and fractional parts. Average cost and percentage rounding are symmetric, with halfway values rounding away from zero. A zero denominator displays 0.00%.
- Adding shares increases exact basis. A partial sale removes a rounded pro-rata portion and leaves the residual basis with the remaining shares. A full sale clears the position. Sales credit the full simulated proceeds.
- SQLite schema version 1 stores `wallets`, `positions`, `orders`, `watchlist_records` and `watchlist_entries`. A single transaction checks and updates cash, positions and the immutable fill. Watchlist order updates are transactional and deleting a list cascades to its memberships.

## Toolchain

| Component | Resolved version |
| --- | --- |
| Flutter and Dart | 3.50.1 stable and 3.14.0 |
| flutter_riverpod and go_router | 3.5.0 and 18.1.5 |
| Drift, drift_flutter and SQLite package | 2.35.4, 0.3.1 and 3.9.2 |
| Material UI and Cupertino icon assets | 1.12.0 and 2.0.0 |
| intl and flutter_lints | 0.20.3 and 6.0.0 |
| drift_dev and build_runner | 2.35.3 and 2.17.1 |
| Android Gradle, AGP and Kotlin | 9.5.0, 9.3.1 and 2.4.20 |

The [Flutter SDK archive](https://docs.flutter.dev/install/archive) lists the stable release. See `pubspec.lock` for the full resolved dependency graph.

## Verification

- A fresh local clone resolved dependencies and launched on Android. Formatting and analysis passed. All 27 host tests passed.
- Both Android integration runs passed across distinct app processes. The second restored the wallet, holdings, order history and watchlist order from the first.
- Earlier profile-mode stress runs reached 61.51–62.33 total ticks per second. The revalidation measured 46.24–61.24 ticks per second and missed the 50-tick target on Watchlists. The emulator exceeded its raster budget. Physical-device frame smoothness remains unverified.

[Testing commands and results](docs/TESTING.md) · [Acceptance matrix](docs/ACCEPTANCE.md) · [Profile data](docs/PERFORMANCE.md) · [Project progress](PROGRESS.md)

## Walkthrough

[Recording script](docs/WALKTHROUGH.md). The video link will be added after recording.
