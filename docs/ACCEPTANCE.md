# Assignment acceptance

The host suite runs with `flutter test`. Tests with a controllable feed use the same providers, routing and rendering as the app. SQLite tests use temporary databases.

| Scenario | Evidence | Status |
| --- | --- | --- |
| Create, rename and confirm deletion of multiple watchlists. Empty list and zero-list states work. | `test/widget/watchlists_page_test.dart`, `test/widget/app_test.dart`, `test/unit/watchlists_test.dart` | Pass |
| Picker contains the ten symbols and disables duplicate membership in the current list. | `test/widget/watchlists_page_test.dart`, `test/unit/watchlists_test.dart`, `test/providers/market_test.dart` | Pass |
| Dragged or removed memberships remain in order on reopening. Deleted lists remove their memberships. | `test/unit/watchlists_test.dart`, `test/widget/watchlists_page_test.dart` | Pass |
| Live quotes remain bound to their symbol after reorder. The same stock in two lists shares its quote, and removing one row leaves the other live. | `test/widget/watchlists_page_test.dart`, `test/providers/market_test.dart` | Pass |
| Watchlist and holding taps prefill the correct stock. Holdings default to Sell. | `test/widget/watchlists_page_test.dart`, `test/widget/holdings_page_test.dart` | Pass |
| The bottom navigation contains Watchlists, Market and Holdings. A market row opens a prefilled ticket, and Back returns to Market. | `test/widget/app_test.dart` | Pass |
| The ten assigned symbols open at their specified prices and update in place. The last-price highlight uses tick direction. Day change uses the reference close. | `test/providers/market_test.dart`, `test/widget/quote_row_test.dart` | Pass |
| Switching rates preserves one scheduler. Pause and disposal stop ticks. The latest quote returns after navigation and unrelated rows skip builds. Reduced motion keeps quotes live. | `test/providers/market_test.dart`, `test/widget/app_test.dart`, `test/widget/quote_row_test.dart` | Pass |
| Live quote and order estimate move together. Submission uses one latest quote even if it changes during persistence. Confirmation retains its actual fill. | `test/widget/ticket_page_test.dart`, `test/providers/ticket_test.dart` | Pass |
| Invalid quantity, insufficient cash and oversell are rejected. A buy for exactly the available balance succeeds. | `test/unit/money_test.dart`, `test/unit/trading_test.dart`, `test/widget/ticket_page_test.dart` | Pass |
| Exact paise multiplication, weighted basis, pro-rata partial sales and full exits. Cash and history have exact execution values. | `test/unit/trading_test.dart`, `test/widget/holdings_page_test.dart` | Pass |
| Storage failure rolls back a trade and offers a retry on the ticket. Concurrent orders cannot overspend and duplicate taps cannot create two fills. | `test/unit/trading_test.dart`, `test/providers/ticket_test.dart`, `test/widget/ticket_page_test.dart` | Pass |
| Wallet, holdings, orders and lists survive on-disk database reopen. A zero wallet and intentionally deleted lists stay that way. | `test/unit/database_test.dart`, `test/unit/trading_test.dart`, `test/unit/watchlists_test.dart` | Pass |
| Holdings show all metrics. Summary and row values agree on the same revision, including with all ten holdings. | `test/unit/portfolio_test.dart`, `test/providers/portfolio_test.dart` | Pass |
| Default P&L order follows price crossings. Symbol and current value sorts use deterministic tie-breaks. Unchanged order and unrelated metrics avoid notifications. | `test/unit/portfolio_test.dart`, `test/providers/portfolio_test.dart`, `test/widget/holdings_page_test.dart` | Pass |
| Gainers and Losers filters update with live P&L crossings. All includes flat rows. | `test/widget/holdings_page_test.dart` | Pass |
| Small screen, large text, contrast, labeled touch targets, keyboard insets, storage loading and startup retry. | `test/widget/accessibility_test.dart`, `test/widget/app_test.dart` | Pass |
| Device end-to-end and force-stop/process restart with both watchlists, cash, positions and history retained. | `integration_test/assignment_test.dart` with the same test database across two launches, PIDs 6407 and 6604 with force-stop between them | Pass |
| Profile-mode throughput and frame budget during scrolling at normal and stress tick rates, including all ten holdings. | [Device profile measurements](PERFORMANCE.md) | Earlier runs passed throughput. The revalidation averaged 46.24 ticks/s on Watchlists. The emulator missed the frame budget. Physical-device smoothness is unverified. |

## Specification cross-check

| Requirement | Evidence and status |
| --- | --- |
| AGENTS.md §§ 3–5 and plan phases 0–2 | Flutter and dependency versions checked against stable release metadata and the lockfile. Feature modules use Riverpod and go_router. The immutable stock catalog, single scheduler, lifecycle and per-symbol quote selectors are covered by host tests. |
| AGENTS.md §§ 6–7 and plan phases 3–5 | The four app flows pass their functional checks above. SQLite schema version 1 and its generated source are committed. The first-launch test covers seeding, reopening, and preservation of intentionally emptied state. |
| AGENTS.md §§ 8–10 and plan phases 6–7 | Host and Android acceptance commands are in [TESTING.md](TESTING.md). Profile measurements document frame budget misses. Physical-device smoothness and iOS execution are open verification items. |
| AGENTS.md §§ 11–12 and plan phase 8 | [README](../README.md), real screenshots, the pinned [CI workflow](../.github/workflows/flutter.yml), and the [walkthrough script](WALKTHROUGH.md) are in the local repository. The owner handles public publication, video recording and submission. |
