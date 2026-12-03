import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/app/app.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/core/database/database_providers.dart';
import 'package:trading_021/core/money/money.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';
import 'package:trading_021/features/trading/data/sqlite_trading.dart';
import 'package:trading_021/features/trading/domain/trading.dart';

import '../support/manual_market.dart';

void main() {
  testWidgets(
    'reorders live, prefills the held stock and removes an exited position',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final market = ManualMarket();
      addTearDown(market.close);
      const reliance = StockSymbol.reliance;
      const tcs = StockSymbol.tcs;
      await tester.runAsync(() async {
        final trading = SqliteTrading(db);
        for (final stock in [reliance, tcs]) {
          await trading.execute((
            symbol: stock,
            side: TradeSide.buy,
            quantity: 2,
            pricePaise: stock.openPaise,
            filledAt: DateTime.utc(2026),
          ));
        }
      });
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

      Future<void> tap(Finder finder) async {
        if (finder.hitTestable().evaluate().isEmpty) {
          await tester.ensureVisible(finder);
        }
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.widgetWithText(NavigationDestination, 'Holdings'));
      final first = find.byKey(const ValueKey(reliance));
      final second = find.byKey(const ValueKey(tcs));
      expect(
        tester.getTopLeft(first).dy,
        lessThan(tester.getTopLeft(second).dy),
      );

      market.emit(tcs, tcs.openPaise + 20);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(first).dy,
        greaterThan(tester.getTopLeft(second).dy),
      );
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('portfolio-pnl'))).data,
        '+₹0.40',
      );
      await tap(find.text('Gainers (1)'));
      expect(first, findsNothing);
      expect(second, findsOneWidget);
      market.emit(tcs, tcs.openPaise - 20);
      await tester.pumpAndSettle();
      expect(find.text('Gainers (0)'), findsOneWidget);
      expect(find.text('No matching holdings'), findsOneWidget);
      await tap(find.text('Losers (1)'));
      expect(second, findsOneWidget);
      expect(first, findsNothing);
      market.emit(tcs, tcs.openPaise + 20);
      await tester.pumpAndSettle();
      await tap(find.text('All (2)'));
      expect(first, findsOneWidget);
      expect(second, findsOneWidget);

      await tap(find.byTooltip('Sort holdings'));
      await tap(find.text('Symbol'));
      expect(
        tester.getTopLeft(first).dy,
        lessThan(tester.getTopLeft(second).dy),
      );
      await tap(find.byTooltip('Sort holdings'));
      await tap(find.text('Current value').hitTestable().last);
      expect(
        tester.getTopLeft(first).dy,
        greaterThan(tester.getTopLeft(second).dy),
      );

      await tap(second);
      expect(find.text('TCS'), findsOneWidget);
      expect(find.text('Available to sell'), findsOneWidget);
      expect(find.text('2 shares'), findsOneWidget);
      await tester.tap(find.byTooltip('Increase quantity'));
      await tester.pump();
      final submit = find.byKey(const ValueKey('submit-order'));
      await tap(submit);
      expect(find.text('Sell TCS'), findsOneWidget);
      expect(find.text(formatPaise((tcs.openPaise + 20) * 2)), findsOneWidget);
      await tap(find.byType(BackButton));
      expect(second, findsNothing);
      expect(first, findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    },
  );
}
