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
import 'package:trading_021/features/trading/presentation/trading_providers.dart';
import 'package:trading_021/features/watchlists/presentation/watchlist_providers.dart';

import '../support/manual_market.dart';

void main() {
  testWidgets('shell uses real tab routes and exposes empty views', (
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
    expect(find.text('RELIANCE'), findsOneWidget);
    await tester.tap(find.text('TCS'));
    await tester.pumpAndSettle();
    expect(find.text('Buy / Sell'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('order-projection'))).data,
      formatPaise(StockSymbol.tcs.openPaise),
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Live Market'), findsOneWidget);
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
    const reliance = StockSymbol.reliance;
    market.emit(reliance, reliance.openPaise + 5);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Market'));
    await tester.pumpAndSettle();
    expect(find.text(formatPaise(reliance.openPaise + 5)), findsOneWidget);
  });
}
