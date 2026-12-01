# 021 Trading App — Autonomous Codex Implementation Plan

Deadline: Friday, 4 December 2026. This plan accompanies `AGENTS.md`, which is the authoritative full assignment specification. Read it completely before editing. All original acceptance scenarios remain mandatory. If this plan conflicts with AGENTS.md, preserve the original assignment requirements first, then AGENTS.md. Do not silently omit any requirement.

## Autonomous execution protocol

- Execute phases 0–8 sequentially in the current repository; do not merely propose a plan. Continue to the next phase without asking for routine confirmation.
- Before starting, inspect existing work, `git status`, AGENTS.md and any existing progress file. Preserve user changes. Resume from the first incomplete phase instead of regenerating completed features.
- Create `PROGRESS.md` with a checkbox for each phase and each acceptance gate, status (pending/in progress/pass/blocked), commands actually run, results, remaining issues and next action. Update it after every phase and before stopping. Never mark untested behavior as verified.
- For each phase: inspect → implement → format → analyze → run relevant tests → fix failures → record evidence → commit actual completed work if authorized → proceed. Run `flutter analyze` and `flutter test` at each applicable gate. Do not ignore failures or disable tests to pass. Use targeted tests while iterating, then the full suite.
- If a dependency or test fails, investigate and try a compatible solution. If blocked by missing permissions, SDK, device or network, record the exact blocker and continue independent tasks. Ask only when a genuinely necessary user decision or permission prevents further safe progress.
- No destructive Git commands, global SDK upgrades, public pushes, account actions or submission without explicit authorization. No real brokerage, backend, API key, or network-dependent runtime. No placeholders in required flows. Never fabricate benchmarks, tests or commit history.
- If execution/session limits interrupt work, persist the checkpoint and provide the exact resume command/prompt. The next session must read AGENTS.md, this plan, PROGRESS.md and Git diff/status before resuming. Do not claim background work is continuing.

## Phase 0 — Environment, baseline and dependency verification

- [ ] Inspect repository, Flutter/Dart versions, `flutter doctor -v`, available devices, Git state and project constraints.
- [ ] Verify current stable compatible versions using official Flutter docs and pub.dev; do not assume version numbers in AGENTS.md are still current. Use latest compatible stable Flutter/Dart, Riverpod 3.x or its supported stable successor, go_router, Drift/SQLite, intl and Flutter lints. Avoid prereleases and legacy Riverpod providers. Report actual resolved versions and any constraints.
- [ ] If empty, initialize Flutter application `trading_021` with Android/iOS support and Git if absent. If existing, extend it.
- [ ] Create PROGRESS.md and map all original feature acceptance scenarios to phases/tests.
- [ ] Run baseline pub get/analyze/test. Record environment blockers.

Gate: project resolves dependencies; baseline results recorded. Commit: `chore: bootstrap flutter trading app`.

## Phase 1 — Architecture, design system and persistence foundation

- [ ] Implement feature-first pragmatic Clean Architecture + MVVM-style Page/State/Notifier, pure domain logic, repositories and Riverpod DI. Use immutable typed states, small Consumer scopes, stable identities and explicit lifecycle ownership.
- [ ] Implement Material 3 fintech theme, INR formatting, shared components, responsive navigation shell with Watchlists, Market and Holdings, ticket and confirmation routes. Optional Trade tab must have a working stock picker.
- [ ] If `flutter_trading_app_ui_showcase.png` is present, use it as visual reference only; derive every displayed financial value from state, not the image.
- [ ] Implement integer paise money utilities and explicit rounding rules. Maintain exact holding cost basis rather than multiplying rounded display averages.
- [ ] Implement transactional Drift/SQLite schema, initialization, migrations and testable repositories for watchlists, ordered membership, wallet, holdings and orders. Seed wallet once (₹5,00,000 per AGENTS.md); never reset on ordinary restart or deletion. Commit generated sources if used so reviewer needs no codegen.
- [ ] Test formatting, precision, database reopening, initialization and rollback foundation.

Gate: runnable shell and working persistence foundation; tests green or blockers documented. Commit: `feat: add app architecture and persistence foundation`.

## Phase 2 — Feature 2: centralized live market

- [ ] Define exactly RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, AXISBANK with simulated starting prices and reference closes.
- [ ] Implement one app-scoped feed with immutable latest quote snapshots, monotonic revisions, bounded positive prices, injectable clock/RNG, current snapshot on subscribe and safe disposal.
- [ ] Default approximately one tick/sec/stock; configurable stress preset at least five ticks/sec/stock (50+ overall). One scheduler; changing rate must not duplicate timers.
- [ ] Implement all-ten-stock Market UI, symbol/LTP/change/change %, tick-direction green/red flash, simulated-market label and rate selector. Daily change uses reference close; flash uses previous tick.
- [ ] Use keyed per-symbol Riverpod selection/subscription; no full-list rebuild per tick, per-row polling or DB writes on ticks. Keep quotes current across routes.
- [ ] Test tick direction, shared quote identity, rate changes, disposal, navigation freshness and unrelated-row rebuild isolation with deterministic feed.

Gate: live market functions at normal/stress rates; deterministic tests pass. Profile evidence collected in Phase 7. Commit: `feat: implement centralized live market feed`.

## Phase 3 — Feature 1: watchlists

- [ ] Create, rename, delete multiple watchlists; select active list; empty state. Validate names and prevent duplicate memberships within a list.
- [ ] Picker exposes all ten stocks, with already-added stocks indicated; add/remove, drag reorder with stable symbol keys and persistent order.
- [ ] Show symbol, LTP, change and change % using the same feed as Market. Removing a row stops that row subscription, not global price updates. Same stock in two lists must show identical quote values.
- [ ] Tap row to open ticket with correct symbol; route contract may be completed in Phase 4. Do not mark full prefill scenario complete until then.
- [ ] Test CRUD, restart restoration including order, deletion persistence, duplicate membership across lists, reorder binding, empty state and navigation.

Gate: watchlist functionality and persistence complete; ticket integration tracked until Phase 4. Commit: `feat: implement persistent watchlists`.

## Phase 4 — Feature 3: trading, wallet and order confirmation

- [ ] Implement Buy/Sell market ticket prefilled from watchlist; holdings integration in Phase 5. Live quote and projected amount, side, integer quantity, available cash or held quantity, inline errors and loading state.
- [ ] Reject fractional, negative, zero, malformed and excessively large quantities safely. Reject insufficient cash or oversell. Revalidate at actual execution, not only using displayed projected value.
- [ ] Capture current LTP once at submission; serialize competing orders; calculate exact quantity × price in paise. Atomically update wallet, holding quantity/cost basis and order record. Buy deducts cash; Sell credits proceeds (simulation design decision); zero holding removed. Preserve cost basis and deterministic partial-sell rounding per AGENTS.md.
- [ ] Prevent double-submit; rollback all writes on failure; show clear errors; successful order opens confirmation with actual execution details. Provide accessible read-only history to demonstrate persistence.
- [ ] Test buy exact balance, insufficient balance, invalid quantity, oversell, repeated buy average, partial/full sell, decimal precision, concurrent orders, duplicate submission, rollback, changing quote and persisted restart state.
- [ ] Verify watchlist prefill end-to-end.

Gate: complete simulated trade lifecycle, atomicity and exact money tests pass. Commit: `feat: execute simulated orders atomically`.

## Phase 5 — Feature 4: holdings and live portfolio

- [ ] Display symbol, quantity, avg cost, LTP, current value and P&L ₹/% for each holding. Empty state and row tap to prefilled ticket.
- [ ] Derive live row metrics and aggregate invested/current/P&L from a coherent quote revision and persisted holdings; total percent is total P&L divided by total invested, not mean row percentages.
- [ ] Sort by P&L descending by default, symbol ascending, current value descending, deterministic symbol tie-break. Reorder dynamically when prices cross; use stable row keys and narrow rebuild scopes, rebuild list ordering only when order actually changes.
- [ ] No database refetch or write per tick. Keep portfolio summary and rows consistent; test buys/sells, zero holding, exact aggregate, dynamic sort, all ten holdings, persisted reopening and ticket prefill.

Gate: all four original features work together; holdings tests pass. Commit: `feat: implement live holdings and portfolio analytics`.

## Phase 6 — End-to-end acceptance and regression tests

- [ ] Audit every requirement and expected scenario in AGENTS.md against actual implementation. Maintain an evidence matrix in PROGRESS.md or `docs/ACCEPTANCE.md` with requirement, test/manual steps, status and evidence.
- [ ] Automated unit/provider/widget tests for financial correctness, feed behavior, stable identities, persistence, errors, empty states and UI interactions. Integration tests: two lists sharing stock; reorder/remove; buy and sell with invalid attempts; confirmation/history; holdings sort; navigation freshness; relaunch restoration.
- [ ] Test true app/process restart on available device or document reproducible manual check if unavailable. Do not equate in-memory provider reset with durable restart.
- [ ] Check small screens, text scaling, keyboard, safe areas, contrast, touch targets and user-friendly error/loading states. Ensure no placeholder or dead controls in required flows.
- [ ] Run formatting, analyzer, full tests and device integration tests where available. Fix regressions.

Gate: full acceptance matrix complete with actual evidence or explicit unverified blockers. Commit: `test: cover end-to-end assignment scenarios`.

## Phase 7 — Performance, UI polish and final verification

- [ ] Run profile mode on actual available device/emulator; normal and >=50 ticks/sec overall for at least 30 seconds per relevant screen while scrolling and trading. Include all ten holdings and live sorting.
- [ ] Record device, refresh rate, actual tick throughput, frame build/raster timings and slow frames using DevTools or timing APIs. Compare with frame budget; investigate visible jank. Do not use debug timings as profile evidence.
- [ ] Verify unrelated cells do not rebuild unnecessarily; no stale ticks, duplicate scheduler, leaking subscriptions or excessive animations. Keep summary consistent; optimize observed bottlenecks, not speculative complexity.
- [ ] Polish visual consistency and dense data readability. Confirm mock status and correct labels. Re-run regression suite after changes.
- [ ] If device/profile unavailable, record precise limitation and manual verification instructions; do not fabricate pass.

Gate: performance evidence and final verification results documented. Commit: `perf: optimize realtime rendering and polish UI`.

## Phase 8 — Delivery and submission readiness

- [ ] Write README.md with exact `flutter pub get && flutter run`, tested versions, platform support, architecture, state/data flow, money/persistence choices, all four features, stress control, test commands, actual results, tradeoffs and known limitations.
- [ ] Add compatible GitHub Actions format/analyze/test workflow if feasible; include pubspec.lock and required generated sources, exclude secrets/build artifacts. Verify fresh checkout run without extra project setup if environment permits.
- [ ] Prepare `docs/WALKTHROUGH.md` with 3–5 minute recording sequence covering every feature, live stress, validation, confirmation, sorting and restart persistence. Use real screenshots only if captured; never invent a video URL.
- [ ] Audit final Git status/history; finish meaningful local commits if authorized. Do not push publicly without permission. Human owner records video, publishes public GitHub repository, attaches video and submits to HR unless explicitly authorized otherwise.
- [ ] Final report: all phases status, feature acceptance matrix, actual commands/results, unresolved blockers, design decisions, repo readiness, exact owner submission steps and deadline. Distinguish implemented from verified and from externally submitted.

Gate: source and README ready; video/public publication remaining clearly identified. Commit: `docs: finalize assignment delivery`.

## Common verification commands

Use actual installed SDK and available device IDs; adjust flags only as necessary and record why.

```sh
flutter --version
flutter doctor -v
flutter pub get
dart format lib test integration_test
flutter analyze
flutter test
flutter devices
flutter test integration_test -d <device-id>
flutter run --profile -d <device-id>
flutter run
```

Run codegen only if chosen dependencies require it during development; commit generated files. Final reviewer must not need codegen or other project-specific setup. Avoid indefinitely blocking on interactive flutter run: use supported session tooling and terminate only your own test processes when done.

## Start / resume prompt

Read AGENTS.md, IMPLEMENTATION_PLAN.md and PROGRESS.md (if present) completely. Execute the implementation plan phase by phase, starting from the first incomplete phase. Implement actual code, run tests, fix errors, update PROGRESS.md and continue automatically through all remaining phases without waiting for routine approval. I authorize meaningful local Git commits for completed milestones, but not public pushes, destructive changes, global SDK upgrades or external submission. If a genuine blocker prevents one phase, document it and continue independent work. Do not stop at planning or claim success without evidence. At session interruption save the checkpoint; at completion give the final verified delivery report.
