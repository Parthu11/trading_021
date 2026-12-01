# AGENTS.md — 021 Trading App | Flutter technical assignment

## 1. Mission and non-negotiable contract
You are the implementation agent for a Flutter developer hiring assignment. Build the complete working application, not a prototype, static mockup, plan-only answer or partial scaffold. Implement, run, test, fix and document each milestone in order. Deadline: Friday, 4 December 2026. AI/LLM usage is explicitly unrestricted by the assignment. The app is a simulation, not a real brokerage. No backend, credentials, API keys, authentication, real trading or network dependency. Use exactly these ten stocks throughout: RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, AXISBANK. Choose reasonable simulated opening prices. The reviewer must be able to run `flutter pub get && flutter run` on a configured Flutter device without any additional project-specific setup. Deliver public GitHub source, README.md with run instructions, and a short walkthrough video demonstrating all four features end-to-end, attached to the submission. The human owner handles public publication and actual video recording/submission unless explicitly authorizing those actions. Never invent links, test results, benchmark numbers or commits.

## 2. Original assignment requirements (acceptance contract)
### Feature 1 — Watchlist
- Multiple watchlists: create, rename, delete.
- Add stocks from a picker containing the ten available stocks; drag to reorder; remove stocks.
- Each row displays symbol, last price, change and change %. Live prices update in place.
- Persist lists and contents (including order) across restart.
- Tap a row to open Buy/Sell ticket prefilled with that stock.
- Acceptance: restore saved lists/stocks on restart; reorder does not bind a tick to the wrong row; removed stock no longer updates that row and remains removed after restart; same stock in two lists has identical live prices; empty list shows empty state; row tap prefills correct symbol. Removing a watchlist row must not stop global updates for that stock elsewhere.

### Feature 2 — Live Prices Mimic
- Display all ten stocks, symbol, LTP, change, change %, brief green/up or red/down flash on update.
- Continuous realistic mock market feed, configurable tick rate (debug setting or constant), single source of price data for entire app, smooth updates.
- Acceptance: only affected cells visibly change and unrelated cells are not unnecessarily rebuilt; smooth scrolling while ticks arrive; stress at 5+ ticks/sec per stock (50+ overall) without noticeable freezes or dropped frames; different flash direction/color for up/down; navigation away/back shows current prices, not stale snapshots.

### Feature 3 — Buy/Sell Ticket
- Prefill stock from watchlist or holding. Inputs: Buy/Sell side and quantity. Live LTP and projected order value update while open.
- Market order executes at current LTP at submission time; order value = integer quantity × that LTP.
- Validate available wallet/margin for Buy and held quantity for Sell. Inline validation errors.
- On successful Buy deduct balance and create/update holding; on Sell reduce holding; record order and navigate to confirmation. Persist wallet balance and order history across restart.
- Acceptance: changing LTP updates quote and projected value; insufficient funds blocks Buy with clear error; Buy deducts exact execution value and updates average cost; oversell blocked; fractional, negative and zero quantities rejected; decimal prices do not introduce visible floating point drift.

### Feature 4 — Holdings
- Display all currently held stocks, symbol, quantity, avg cost, LTP, current value, P&L in rupees and percent.
- Live LTP/P&L; sortable by P&L, symbol and current value; default P&L descending.
- Top aggregate: total invested, current value, total P&L rupees and percent.
- Tap row opens prefilled ticket; empty state; persist holdings across restart.
- Acceptance: Buy creates/updates qty and avg cost; sell to zero removes holding; ticks update P&L without refetching or rebuilding entire list; P&L sort dynamically reorders as prices move; aggregate exactly matches individual rows at any moment; all ten holdings remain smooth while scrolling/ticking.

### Evaluation criteria
Clean readable code; sensible architecture/folders; correct realtime behavior under load; money/decimal handling; error/edge-case handling; thoughtful dense UI; clear commit history.

## 3. Technology decisions (November 30, 2026)
- Use latest compatible **stable** Flutter SDK (Flutter 3.50 release announced Nov 11, 2026) and bundled Dart; verify installed `flutter --version`, `dart --version`, `flutter doctor -v`. Do not silently upgrade global SDK or modify unrelated projects. If installed SDK is older, report it and choose compatible stable dependencies or request permission for upgrade. No beta/master dependencies.
- Use Riverpod 3.x (pub.dev lists flutter_riverpod 3.5.0 at writing), manual typed Notifier/AsyncNotifier/Provider/family APIs. Avoid legacy StateNotifierProvider, StateProvider and ChangeNotifierProvider; avoid experimental APIs. No second state management framework. Prefer manual providers and Dart immutable models to reduce setup and generated boilerplate.
- Feature-first, pragmatic Clean Architecture + MVVM-style presentation (Page/View, immutable State, Notifier/ViewModel), repository interfaces and dependency injection using providers. Domain logic pure Dart; do not add empty layers or use cases for trivial operations.
- Use go_router latest compatible stable for tab shell and ticket/confirmation routes; use Material 3 design components and design tokens. Verify actual current SDK/package import and API conventions using official docs and pub.dev before coding.
- Use Drift with SQLite transactions for durable wallet, order history, holdings and watchlist mutations. Select current stable compatible drift, drift_flutter and dev dependencies if needed; verify supported Android/iOS native setup. Commit generated sources if used; reviewers must not run build_runner. If package compatibility blocks Drift, use another proven transactional SQLite implementation and document decision; do not substitute separate non-atomic preferences writes for financial state. Shared preferences optional only for UI settings.
- intl for INR formatting if needed; flutter_test and integration_test (SDK), fake implementations for deterministic tests, flutter_lints or current official equivalent. No network images/fonts required; use system fonts and bundled assets. Avoid packages without clear need.
- Resolve versions with `flutter pub add` / pub.dev stable metadata, `flutter pub outdated`, and SDK constraints. Commit pubspec.lock for the application. Record actual versions in README. Do not blindly force latest incompatible major versions.
- References: https://docs.flutter.dev/app-architecture/recommendations ; https://docs.flutter.dev/release/whats-new ; https://riverpod.dev/docs/3.0_migration ; https://pub.dev/packages/flutter_riverpod ; https://pub.dev/packages/go_router ; https://pub.dev/packages/drift ; https://docs.flutter.dev/perf/best-practices ; https://docs.flutter.dev/testing/overview .

## 4. Proposed structure (adapt names if existing project requires)
```text
lib/
  main.dart
  app/ (app.dart, router.dart, theme/, bootstrap.dart)
  core/ (money/, errors/, formatting/, widgets/, database/)
  features/
    market/ (domain/, data/, presentation/)
    watchlists/ (domain/, data/, presentation/)
    trading/ (domain/, data/, presentation/)
    holdings/ (domain/, data/, presentation/)
    settings/ (presentation/)
test/ (unit/, providers/, widget/)
integration_test/
README.md
AGENTS.md
```
Use page/state/provider files in presentation; keep widgets small and reusable where helpful. Keep trading, wallet and holdings persistence under one transactional ownership boundary. Avoid circular dependencies, singleton globals, giant widgets, business logic in build methods, duplicated feeds or duplicated mutable state. Use typed models and errors, null safety, const, descriptive names, small functions and comments explaining non-obvious decisions.

## 5. Market feed and real-time state design
- Define StockSymbol (enum or validated value), StockDefinition, Quote (symbol, pricePaise, referenceClosePaise, previousTickPaise, sequence, timestamp) and MarketTick. Immutable equality. Use illustrative opening prices in INR: RELIANCE 2954.70, TCS 3928.60, INFY 1586.20, HDFCBANK 1634.90, ICICIBANK 1252.40, SBIN 840.30, ITC 456.75, LT 3612.80, BHARTIARTL 1165.20, AXISBANK 1098.60. Seed reference close explicitly; day change = LTP − reference close, while flash direction = LTP − previous tick (not day change).
- One app-scoped market repository owns latest immutable quote per symbol, global monotonic revision and a broadcast stream or equivalent keyed subscriptions. Seed all prices synchronously before screens use them. One scheduler, randomized bounded positive price movements in paise, stagger updates across symbols. Default ~1 tick/sec/stock; stress preset >=5 ticks/sec/stock, optional 10. Config changes cancel/replace scheduler cleanly, never create duplicate feed. Injectable clock/RNG/manual feed for tests. Track actual tick count in debug mode.
- Provider scope is app lifetime, not per tab or route. Dispose timers and stream subscriptions correctly. On resume ensure feed/current state remains correct; do not promise OS background execution. No per-row timer or polling. No DB writes per market tick.
- Expose per-symbol quote provider/family with replay/current snapshot on subscription, dedup unchanged values and use narrow `select`/Consumer scopes. A map-based provider with per-key immutable selection is acceptable if verified; no entire-page watch of changing map. Row keys are `ValueKey(symbol)` (or stable list+symbol identifier), never index. Use localized flash animation (short ~200 ms, cancellation/restart safe), avoid flashing unrelated cells and unnecessary layout; support reduced motion. Keep display current on navigation and share identical quote data everywhere.
- Portfolio derivation: capture one immutable market revision plus holdings snapshot; compute row metrics and summary from same snapshot. Publish consistently (no independently computed mismatched totals). Separate selected sort order and sorted symbol IDs from row data; only update list order when IDs change, with stable deterministic symbol tie-break and keyed rows. Individual row consumers subscribe to selected metrics. If batching presentation to frame cadence, keep execution quote unthrottled and portfolio rows/summary on same published revision. Do not use throttling to hide lost or stale execution ticks.

## 6. Financial domain and persistence
- All stored prices, balances, order values and total cost basis are integer paise; use exact integer operations, never double for financial amounts. Validate bounded quantities and amounts within safe integer range (including web if supported). Format rupees with Indian grouping and two decimals. Percent display can be rounded using rational/integer arithmetic; define half-up or explicit symmetric rounding for negative values. Zero-denominator percent is 0 or an explicitly documented dash. Never use rounded display average to compute invested or realized cost.
- Initial wallet default ₹5,00,000.00 (design decision), empty holdings and orders, optional default empty Favorites watchlist; seed only on true first launch, never reset an existing zero balance or user-deleted lists. Model cost basis as total remaining invested paise, quantity positive integer. Avg cost displayed = total basis / quantity rounded to paise; weighted average on additional Buy derives from exact accumulated cost.
- Buy: at submit, synchronously capture authoritative latest quote once; parse and validate positive whole quantity (reject decimals, negatives, zero, non-numeric/overflow); inside serialized repository operation/transaction recheck funds, compute value, deduct exact balance, add qty and cost basis, record immutable order (ID, symbol, side, quantity, execution LTP, total, timestamp). On Sell credit proceeds to wallet (explicit simulation decision); check qty held, reduce basis pro-rata using deterministic integer rounding, preserve residual basis for remaining shares, remove holding and residual basis if qty becomes zero. Realized P&L optional; holdings show unrealized P&L only. No fees, taxes, leverage or short selling.
- Transaction atomically changes wallet, holdings and orders; serialize concurrent submissions, disable pending submit and prevent double-tap duplicate. Capture price at accepted submit, do not reread quote after async storage. On storage failure rollback and show inline/retryable error; never report success before commit. Confirmation uses execution record, not changing live quote.
- SQLite schema with migration version, wallet singleton, holding keyed by symbol, order IDs, watchlist stable IDs, watchlist entries with unique (list ID,symbol) and positions. Foreign keys/cascade or equivalent transactional delete. Reorder persisted atomically, no duplicates within list, rename trimmed nonempty, sensible length limit, delete confirmation, select fallback after deletion; allow zero lists and empty lists. Initialize once, expose loading/error/retry. Do not silently discard corrupt data. No production reset control; debug reset if needed requires confirmation.
- P&L row: invested = exact remaining basis; current = qty × LTP; P&L = current − invested; percent = P&L / invested × 100. Aggregate sums exact row amounts; percent = aggregate P&L / aggregate invested × 100, not sum/mean of row percentages. Sort P&L by rupee amount unless UI explicitly says percent; symbol ascending; current value descending; tie symbol ascending.

## 7. UI implementation specification
Use a modern light fintech interface (optional dark theme only after essentials). Navy/blue primary, green positive/Buy, red negative/Sell, neutral surfaces, Material typography, tabular numeric figures, accessible contrast and directional indicators beyond color. No fake live-market claims: visible simulated market label. Responsive safe areas, text scaling, keyboard behavior, minimum touch targets, no overflow on small phones. No extra login/splash onboarding or unrelated features.
- Navigation: Watchlists, Market, Holdings; optional Trade tab only if it offers stock selection. Preserve tab state. Routes for ticket with validated symbol and optional side, confirmation with order ID, and optional history/debug settings. Back from confirmation returns to meaningful origin; never re-submit.
- Watchlists: tabs/chips for lists, manage menu create/rename/delete, add picker with search optional and already-added disabled, drag handles, remove action, stable row keys, empty CTA. Rows show symbol/price/change/percent, tap opens ticket.
- Market: all ten rows, dense aligned values, live status and rate selector (normal/stress), row-local up/down flash; current quotes stay current when navigating back. Optional tap opens ticket.
- Ticket: prefilled symbol, live LTP, side toggle, available cash or held qty, integer input with +/- controls, live projected value, inline validation, submit loading/disabled state, market-only order note: executes at current simulated LTP at submit. No misleading real order types. Confirmation shows exact fill and balance, actions back/view holdings. Optional read-only order history accessible for persistence demonstration.
- Holdings: summary card, sort menu P&L/symbol/current value; dense rows with all required metrics; tap opens ticket; empty state with market CTA. Keep sorting live, stable and deterministic. Do not use illustrative summary values as actual calculations.
- If owner supplies design mockup, treat it as visual reference, not exact financial data; functional requirements override decorative elements.

## 8. Agent execution roadmap — implement sequentially
For each phase: inspect existing files, implement, format, analyze, run relevant tests, fix failures, update checklist, then continue. Do not stop at planning or ask routine questions. Ask only for destructive changes, credentials, external publication or truly blocking choices. Work within repo; preserve user files; avoid unrelated changes. If an existing implementation is present, extend rather than regenerate. If empty, initialize Flutter project (project name `trading_021`, Android/iOS first; other platforms only if supported), initialize git if absent. Do not overwrite existing AGENTS.md without retaining user instructions.

- [ ] Phase 0 — inspect repository, SDK, devices, dependencies; establish baseline and task checklist. Verify stable versions and document constraints. Commit scaffold if authorized.
- [ ] Phase 1 — theme, navigation, models, money utilities, database/repositories, bootstrap, fakes; test formatting/rounding/migrations/first launch.
- [ ] Phase 2 — centralized market feed, per-symbol state, configurable rate, market screen, flashes, lifecycle; deterministic feed and rebuild tests.
- [ ] Phase 3 — complete watchlist CRUD, picker, reorder/remove, durable storage, ticket route contract; restart and binding tests.
- [ ] Phase 4 — trading repository with atomic order execution, wallet, holding updates, history, validation, ticket UI and confirmation; financial unit + failure/concurrency tests.
- [ ] Phase 5 — holdings portfolio derivation, live summary, sorting, row rebuild isolation, navigation; consistency and full-ten-stock tests.
- [ ] Phase 6 — end-to-end integration, restart tests, profile-mode stress testing, accessibility, empty/error/loading states, UI polish. Fix all reproducible issues.
- [ ] Phase 7 — README, architecture notes, screenshots if possible, CI, walkthrough script, final audit against every original acceptance scenario. Report actual results and remaining blockers. Human owner publishes and records/submits unless explicitly authorized.

## 9. Test matrix (mandatory)
- Pure unit: exact decimal multiplication (₹0.10 × 3 = ₹0.30), invalid quantities, buy equal to available balance, insufficient buy, oversell, sell all, multiple buys weighted cost, partial sell basis rounding/residual, zero denominator, large values, aggregate consistency, sort tie-breaks, tick/reference change distinction.
- Repository: transaction rollback on injected write failure; no duplicate order under double submit; serialized competing trades cannot overspend; captured execution quote remains stable despite later ticks; new process/reopened DB restores wallet, history, holdings, watchlists/order; no reseed after deleting everything. Use isolated temp/in-memory DB as appropriate, and file DB for reopen tests.
- Provider: one source for duplicate stock across lists/ticket/holdings; remove/reorder does not attach wrong symbol; navigation returns latest price; unrelated row not notified/rebuilt; rate switch does not multiply timers; clean disposal; portfolio summary/rows match per revision, dynamic sort crossings.
- Widget: empty lists/holdings, CRUD/picker/reorder, correct ticket prefill from both screens, live projected value, inline errors, confirmation, no overflow at typical small width/text scale; up/down flash; use deterministic injected feed and avoid pumpAndSettle with infinite animations/timers.
- Integration: create two watchlists with shared symbol; reorder and remove; buy then sell including invalid trade; view holdings and sort; navigate away/back; persist and restore after true relaunch; all ten held in stress setup. Verify cash, history, exact quantities and P&L. If device restart automation is unavailable, provide reproducible manual steps and distinguish from automated tests.
- Performance: profile mode on actual available device/emulator using DevTools or integration timing APIs; test normal and >=50 ticks/sec overall for at least 30 seconds while scrolling Market, Watchlists, Holdings and ticket. Record device, refresh rate, observed tick throughput, frame build/raster metrics and slow frames; target frame budget ~16.7ms at 60Hz (8.3ms at 120Hz), no noticeable jank. Use rebuild counters/debug tools separately, not debug timings as performance proof. Avoid claiming pass without evidence. Document limitations if no device/profile access.

## 10. Commands and quality gates
```sh
flutter --version
flutter doctor -v
flutter pub get
# Only during development if codegen is used:
dart run build_runner build --delete-conflicting-outputs
# Commit generated output, so reviewer does not need codegen.
dart format .
flutter analyze
flutter test
flutter test integration_test -d <device-id>
flutter run --profile -d <device-id>
flutter run
```
Run applicable commands in actual environment, correct command flags for current SDK, no secret or destructive global commands. Verify clean clone `flutter pub get && flutter run` with no extra setup. Add CI for format/analyze/tests using compatible stable Flutter (pin tested version if practical). Do not fabricate passing tests or skip a required feature silently.

## 11. Git and delivery
Use small meaningful commits reflecting real completed work if owner authorizes local commits: `chore: bootstrap flutter app`, `feat: implement shared mock market feed`, `feat: persist and manage watchlists`, `feat: execute simulated market orders atomically`, `feat: derive live holdings and portfolio metrics`, `test: cover trading and realtime scenarios`, `docs: add setup and walkthrough`. Never rewrite history, fake dates, commit secrets, publish or push without owner authorization. Include pubspec.lock and required generated sources; exclude build outputs and local credentials.
README: project overview and simulation disclaimer, exact run commands, tested Flutter/Dart/package versions, platform support, architecture diagram (text/Mermaid), single-feed and row rebuild strategy, transaction/money decisions, persistence schema, all features, rate control/stress instructions, test commands and actual results, known limitations, screenshots if real, walkthrough link placeholder until owner provides actual link. Include short tradeoffs and assumptions; no personal email or hiring correspondence in public repo.
Walkthrough (~3–5 min recommended, not an email constraint): 0:00 app overview; 0:30 create/rename lists, add shared stocks, reorder/remove; 1:10 market and stress, navigate and scroll; 1:45 ticket live LTP, invalid buy/quantity, successful buy and confirmation; 2:30 holdings summary/sort, invalid oversell, partial/full sell; 3:15 restart and prove persisted lists/wallet/history/holdings; 4:00 explain architecture/tests briefly. Owner records and attaches or supplies accessible link as HR directs.

## 12. Definition of done and reporting
All four original features and every acceptance scenario implemented and mapped to tests or reproducible manual checks. No placeholder screens/TODOs in required paths, no known critical bugs, no backend or extra setup. Analyze/tests green where executable; actual profile evidence or explicitly identified blocker. README and source complete, clear local commit history where authorized. Final agent response must list implemented features, files, commands actually run with results, remaining blockers, design decisions, and exact next steps for owner to publish repo, record video and submit by Dec 4. Never claim external submission or recording was done unless actually done.
