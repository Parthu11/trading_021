import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/app/app.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/core/database/database_providers.dart';
import 'package:trading_021/core/money/money.dart';
import 'package:trading_021/features/holdings/domain/portfolio.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';
import 'package:trading_021/features/trading/data/sqlite_trading.dart';
import 'package:trading_021/features/trading/domain/trading.dart';
import 'package:trading_021/features/watchlists/data/sqlite_watchlists.dart';

import '../test/support/manual_market.dart';

const _restore = bool.fromEnvironment('VERIFY_RESTART');
const _run = String.fromEnvironment('ACCEPTANCE_RUN_ID');
const _reliance = StockSymbol.reliance;
const _tcs = StockSymbol.tcs;
const _wallet = 48610000;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    _restore
        ? 'restores committed state in a new app process'
        : 'trades end to end using persistent SQLite',
    (tester) async {
      expect(
        _restore && _run.isEmpty,
        false,
        reason: 'Use the same ACCEPTANCE_RUN_ID for both runs.',
      );
      final run = _run.isEmpty
          ? DateTime.now().microsecondsSinceEpoch.toString()
          : _run;
      expect(run, matches(RegExp(r'^[a-zA-Z0-9_]+$')));
      final db = AppDatabase(driftDatabase(name: 'acceptance_$run'));
      final market = ManualMarket();
      final flows = _Flows(tester);
      debugPrint('021 acceptance process PID=$pid run=$run restore=$_restore');

      market.emit(_reliance, _restore ? 310000 : 300000);
      market.emit(_tcs, 400000);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            marketFeedProvider.overrideWithValue(market),
          ],
          child: const TradingApp(),
        ),
      );
      await tester.pumpAndSettle();

      if (!_restore) {
        await flows.exerciseAssignment(market);
      }
      await _assertPersisted(db);

      if (_restore) {
        expect(find.text('Favorites'), findsOneWidget);
        expect(find.text('Research'), findsOneWidget);
        final tcs = find.byKey(const ValueKey(_tcs));
        final reliance = find.byKey(const ValueKey(_reliance));
        expect(
          tester.getTopLeft(tcs).dy,
          lessThan(tester.getTopLeft(reliance).dy),
        );
        expect(find.text('INFY'), findsNothing);
        await flows.tap(find.text('Research'));
        expect(find.text(formatPaise(310000)), findsOneWidget);
        await flows.tap(find.text('RELIANCE'));
        expect(find.text(formatPaise(_wallet)), findsOneWidget);
        await flows.back();
        await flows.tap(find.byTooltip('Order history'));
        await flows.waitFor(find.text('Sell RELIANCE'));
        await flows.back();
        await flows.tab('Holdings');
        await flows.waitFor(find.text('+₹200.00'));
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
      await market.close();
    },
  );
}

Future<void> _assertPersisted(AppDatabase db) async {
  final lists = await SqliteWatchlists(db).watchLists().first;
  expect(lists.map((list) => list.name), ['Favorites', 'Research']);
  expect(lists[0].symbols, [_tcs, _reliance]);
  expect(lists[1].symbols, [_reliance]);
  final trading = SqliteTrading(db);
  final account = await trading.watchAccount().first;
  expect(account.balancePaise, _wallet);
  expect(account.holdings[_reliance], (
    symbol: _reliance,
    quantity: 2,
    basisPaise: 600000,
  ));
  expect(account.holdings[_tcs], (
    symbol: _tcs,
    quantity: 2,
    basisPaise: 800000,
  ));
  final orders = await trading.watchOrders().first;
  expect(orders.map((order) => order.side), [
    TradeSide.sell,
    TradeSide.buy,
    TradeSide.buy,
  ]);
  expect(orders.map((order) => order.valuePaise), [310000, 800000, 900000]);
  expect(orders.first.balancePaise, _wallet);
}

class _Flows {
  const _Flows(this.tester);

  final WidgetTester tester;

  Future<void> waitFor(Finder finder, {bool present = true}) async {
    final wait = Stopwatch()..start();
    while (finder.evaluate().isNotEmpty != present &&
        wait.elapsed < const Duration(seconds: 15)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      finder,
      present ? findsWidgets : findsNothing,
      reason: present
          ? tester
                .widgetList<Text>(find.byType(Text))
                .map((text) => text.data)
                .join(' | ')
          : null,
    );
  }

  Future<void> tap(Finder finder) async {
    await waitFor(finder);
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pump();
    }
    expect(finder.hitTestable(), findsOneWidget);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> back() => tap(find.byType(BackButton));

  Future<void> tab(String label) =>
      tap(find.widgetWithText(NavigationDestination, label));

  Future<void> add(String symbol) async {
    final empty = find.text('Add stock');
    await tap(empty.evaluate().isEmpty ? find.byTooltip('Add stock') : empty);
    await tap(find.byKey(ValueKey('pick-$symbol')));
    await waitFor(find.byKey(ValueKey(StockSymbol.parse(symbol)!)));
    await tester.pumpAndSettle();
  }

  Future<void> typeQuantity(String amount) async {
    final quantity = find.byKey(const ValueKey('order-quantity'));
    await waitFor(quantity);
    await tester.ensureVisible(quantity);
    await tester.pump();
    await tester.enterText(quantity, amount);
    await tester.pump();
    await waitFor(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.key == const ValueKey('order-quantity') &&
            widget.controller?.text == amount,
      ),
    );
  }

  Future<void> stepQuantity(int steps) async {
    final label = steps > 0 ? 'Increase quantity' : 'Decrease quantity';
    for (var step = 0; step < steps.abs(); step++) {
      await tap(find.byTooltip(label));
    }
  }

  Future<void> place() => tap(
    find.byWidgetPredicate(
      (widget) =>
          widget is FilledButton &&
          widget.key == const ValueKey('submit-order') &&
          widget.onPressed != null,
    ),
  );

  Future<void> exerciseAssignment(ManualMarket market) async {
    await add('RELIANCE');
    await add('TCS');
    await add('INFY');
    final drag = find.byKey(const ValueKey('drag-RELIANCE'));
    final gesture = await tester.startGesture(tester.getCenter(drag));
    for (var step = 0; step < 5; step++) {
      await gesture.moveBy(const Offset(0, 11));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    await tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is IconButton &&
            widget.tooltip == 'Remove INFY' &&
            widget.onPressed != null,
      ),
    );
    await waitFor(find.text('INFY'), present: false);

    await tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is PopupMenuButton &&
            widget.tooltip == 'Manage watchlists' &&
            widget.enabled,
      ),
    );
    await tap(find.text('Create watchlist'));
    await tester.enterText(find.byType(TextFormField), 'Research');
    await tap(find.text('Create'));
    await waitFor(
      find.byWidgetPredicate(
        (widget) =>
            widget is ChoiceChip &&
            widget.selected &&
            widget.label is Text &&
            (widget.label as Text).data == 'Research',
      ),
    );
    await add('RELIANCE');
    expect(find.text(formatPaise(300000)), findsOneWidget);
    await tap(find.text('Favorites'));
    expect(find.text(formatPaise(300000)), findsOneWidget);
    await tap(find.text('RELIANCE'));
    await typeQuantity('1.5');
    await place();
    expect(find.textContaining('Enter a whole quantity'), findsOneWidget);
    await stepQuantity(3);
    await place();
    await waitFor(find.text('Order filled'));
    expect(find.text('₹9,000.00'), findsOneWidget);
    await back();

    await tab('Market');
    expect(find.text('Simulated market'), findsOneWidget);
    await tap(find.text('TCS'));
    await tap(find.widgetWithText(FilledButton, 'Sell'));
    expect(find.text('Available to sell'), findsOneWidget);
    await tap(find.widgetWithText(FilledButton, 'Buy'));
    await stepQuantity(1);
    await place();
    await waitFor(find.text('Buy TCS'));
    await tap(find.text('View holdings'));
    await tap(find.byTooltip('Sort holdings'));
    await tap(
      find.widgetWithText(PopupMenuItem<HoldingsSort>, 'Current value'),
    );
    await tap(find.byKey(const ValueKey(_reliance)));
    expect(find.text('Available to sell'), findsOneWidget);
    await stepQuantity(3);
    await place();
    expect(
      find.textContaining('You do not hold enough shares'),
      findsOneWidget,
    );
    market.emit(_reliance, 310000);
    await tester.pumpAndSettle();
    await stepQuantity(-3);
    await place();
    await waitFor(find.text('Sell RELIANCE'));
    expect(find.text(formatPaise(_wallet)), findsOneWidget);
    await back();
    await waitFor(find.text('+₹200.00'));
    await tap(find.byTooltip('Order history'));
    await waitFor(find.text('Sell RELIANCE'));
    await waitFor(find.text('Buy TCS'));
    await back();
    await tab('Market');
    expect(find.text(formatPaise(310000)), findsOneWidget);
  }
}
