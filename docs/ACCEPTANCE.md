# Assignment acceptance

The host suite runs with `flutter test`. Tests with a controllable feed use the same providers, routing and rendering as the app. SQLite tests use temporary databases.

| Scenario | Evidence | Status |
| --- | --- | --- |
| Create, rename and confirm deletion of multiple watchlists. Empty list and zero-list states work. | `test/widget/watchlists_page_test.dart`, `test/widget/app_test.dart`, `test/unit/watchlists_test.dart` | Pass |
| Picker contains the ten symbols and disables duplicate membership in the current list. | `test/widget/watchlists_page_test.dart`, `test/unit/watchlists_test.dart`, `test/providers/market_test.dart` | Pass |
| Dragged or removed memberships remain in order on reopening. Deleted lists remove their memberships. | `test/unit/watchlists_test.dart`, `test/widget/watchlists_page_test.dart` | Pass |
| Live quotes remain bound to their symbol after reorder. The same stock in two lists shares its quote, and removing one row leaves the other live. | `test/widget/watchlists_page_test.dart`, `test/providers/market_test.dart` | Pass |
| Watchlist and holding taps prefill the correct stock. Holdings default to Sell. | `test/widget/watchlists_page_test.dart`, `test/widget/holdings_page_test.dart` | Pass |
| Ten seeded quotes update in place. A tick's direction uses the previous tick and day change uses the reference close. | `test/providers/market_test.dart`, `test/widget/quote_row_test.dart` | Pass |
| Switching rates preserves one scheduler. Pause and disposal stop ticks. The latest quote returns after navigation and unrelated rows skip builds. | `test/providers/market_test.dart`, `test/widget/app_test.dart`, `test/widget/quote_row_test.dart` | Pass |
| Live quote and order estimate move together. Submission uses one latest quote even if it changes during persistence. Confirmation retains its actual fill. | `test/widget/ticket_page_test.dart`, `test/providers/ticket_test.dart` | Pass |
| Invalid quantity, insufficient cash and oversell are rejected. A buy for exactly the available balance succeeds. | `test/unit/money_test.dart`, `test/unit/trading_test.dart`, `test/widget/ticket_page_test.dart` | Pass |
| Exact paise multiplication, weighted basis, pro-rata partial sales and full exits. Cash and history have exact execution values. | `test/unit/trading_test.dart`, `test/widget/holdings_page_test.dart` | Pass |
| Storage failure rolls back a trade, concurrent orders cannot overspend, and duplicate taps cannot create two fills. | `test/unit/trading_test.dart`, `test/providers/ticket_test.dart` | Pass |
| Wallet, holdings, orders and lists survive on-disk database reopen. A zero wallet and intentionally deleted lists stay that way. | `test/unit/database_test.dart`, `test/unit/trading_test.dart`, `test/unit/watchlists_test.dart` | Pass |
| Holdings show all metrics. Summary and row values agree on the same revision, including with all ten holdings. | `test/unit/portfolio_test.dart`, `test/providers/portfolio_test.dart` | Pass |
| Default P&L order follows price crossings. Symbol and current value sorts use deterministic tie-breaks. Unchanged order and unrelated metrics avoid notifications. | `test/unit/portfolio_test.dart`, `test/providers/portfolio_test.dart`, `test/widget/holdings_page_test.dart` | Pass |
| Small screen, large text, labeled touch targets, keyboard insets and retry after startup storage error. | `test/widget/accessibility_test.dart` | Pass |
| Device end-to-end and force-stop/process restart with both watchlists, cash, positions and history retained. | `integration_test/assignment_test.dart` with the same test database across two launches, PIDs 4968 and 5150 with force-stop between them | Pass |
| Profile-mode throughput and frame budget during scrolling at normal and stress tick rates, including all ten holdings. | [Device profile measurements](PERFORMANCE.md) | Throughput passes. Both emulator runs exceeded the raster budget. Physical-device smoothness is unverified. |
