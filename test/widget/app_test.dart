import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/app/app.dart';
import 'package:trading_021/core/database/database_providers.dart';
import 'package:trading_021/core/money/money.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';
import 'package:trading_021/features/trading/domain/trading.dart';
import 'package:trading_021/features/trading/presentation/ticket_page.dart';
import 'package:trading_021/features/trading/presentation/trading_providers.dart';
import 'package:trading_021/features/watchlists/presentation/watchlist_providers.dart';

import '../support/manual_market.dart';

void main() {
  testWidgets('the three-tab shell opens a ticket for every Market stock', (
    tester,
  ) async {
    final market = ManualMarket();
    final ready = Completer<void>();
    addTearDown(market.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseReadyProvider.overrideWith((_) => ready.future),
          marketFeedProvider.overrideWithValue(market),
          accountProvider.overrideWith(
            (_) => Stream.value(AccountSnapshot(initialWalletPaise, const [])),
          ),
          watchlistsProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: const TradingApp(),
      ),
    );
    expect(find.bySemanticsLabel('Opening local storage'), findsOneWidget);
    ready.complete();
    await tester.pumpAndSettle();
    expect(find.text('No watchlists'), findsOneWidget);
    expect(
      tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((tab) => tab.label),
      ['Watchlists', 'Market', 'Holdings'],
    );
    await tester.tap(find.widgetWithText(NavigationDestination, 'Market'));
    await tester.pumpAndSettle();
    expect(find.text('Live Market'), findsOneWidget);
    final marketScroll = find.descendant(
      of: find.byKey(const PageStorageKey('market-scroll')),
      matching: find.byType(Scrollable),
    );
    for (final stock in StockSymbol.values) {
      final row = find.byKey(ValueKey(stock));
      await tester.scrollUntilVisible(row, 100, scrollable: marketScroll);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text('Buy / Sell'), findsOneWidget);
      expect(tester.widget<TicketPage>(find.byType(TicketPage)).symbol, stock);
      expect(find.widgetWithText(FilledButton, 'Buy'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Sell'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('order-projection')))
            .data,
        formatPaise(stock.openPaise),
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Buy / Sell'), findsNothing);
      expect(marketScroll, findsOneWidget);
    }
    const reliance = StockSymbol.reliance;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey(reliance)),
      -100,
      scrollable: marketScroll,
    );
    await tester.tap(find.widgetWithText(NavigationDestination, 'Holdings'));
    await tester.pumpAndSettle();
    expect(find.text('No holdings yet'), findsOneWidget);

    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(market.active, false);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(market.active, true);
    market.emit(reliance, reliance.openPaise + 5);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Market'));
    await tester.pumpAndSettle();
    expect(find.text(formatPaise(reliance.openPaise + 5)), findsOneWidget);
  });
}
