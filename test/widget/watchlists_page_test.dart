import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/app/app.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/core/database/database_providers.dart';
import 'package:trading_021/core/money/money.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';

import '../support/manual_market.dart';

void main() {
  testWidgets(
    'manages lists, keeps live quotes linked after reorder and removes one membership',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final market = ManualMarket();
      addTearDown(market.close);
      await tester.runAsync(db.initialize);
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
      expect(find.text('No stocks in this list'), findsOneWidget);

      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> addStock(String ticker) async {
        final emptyAdd = find.text('Add stock');
        await tap(
          emptyAdd.evaluate().isEmpty ? find.byTooltip('Add stock') : emptyAdd,
        );
        await tap(find.byKey(ValueKey('pick-$ticker')));
      }

      await addStock('RELIANCE');
      await addStock('TCS');

      final reliance = find.byKey(const ValueKey(StockSymbol.reliance));
      final tcs = find.byKey(const ValueKey(StockSymbol.tcs));
      expect(
        tester.getTopLeft(reliance).dy,
        lessThan(tester.getTopLeft(tcs).dy),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('drag-RELIANCE'))),
      );
      await tester.pump();
      for (var step = 0; step < 5; step++) {
        await gesture.moveBy(const Offset(0, 11));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(reliance).dy,
        greaterThan(tester.getTopLeft(tcs).dy),
      );

      const current = 295999;
      market.emit(StockSymbol.reliance, current);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: reliance,
          matching: find.text(formatPaise(current)),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tcs, matching: find.text(formatPaise(current))),
        findsNothing,
      );

      await tap(find.byTooltip('Manage watchlists'));
      await tap(find.text('Create watchlist'));
      await tap(find.text('Create'));
      expect(find.text('Enter a list name.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Tech');
      await tap(find.text('Create'));
      await addStock('RELIANCE');
      expect(find.text(formatPaise(current)), findsOneWidget);
      await tap(find.byTooltip('Add stock'));
      final pickerRow = tester.widget<ListTile>(
        find.byKey(const ValueKey('pick-RELIANCE')),
      );
      expect(pickerRow.enabled, false);
      final pickerScroll = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      );
      for (final stock in StockSymbol.values.skip(1)) {
        final option = find.byKey(ValueKey('pick-${stock.ticker}'));
        await tester.scrollUntilVisible(option, 75, scrollable: pickerScroll);
        expect(tester.widget<ListTile>(option).enabled, true);
      }
      await tap(find.byTooltip('Close stock picker'));

      await tap(find.byTooltip('Manage watchlists'));
      await tap(find.text('Rename watchlist'));
      await tester.enterText(find.byType(TextFormField), 'Growth');
      await tap(find.text('Rename'));
      await tap(find.text('Favorites'));
      await tap(find.byTooltip('Remove RELIANCE'));
      expect(reliance, findsNothing);

      await tap(find.text('Growth'));
      market.emit(StockSymbol.reliance, current + 1);
      await tester.pumpAndSettle();
      expect(find.text(formatPaise(current + 1)), findsOneWidget);
      await tap(find.text('RELIANCE'));
      expect(find.text('Buy / Sell'), findsOneWidget);
      await tap(find.byType(BackButton));

      await tap(find.byTooltip('Manage watchlists'));
      await tap(find.text('Delete watchlist'));
      expect(find.text('Delete watchlist?'), findsOneWidget);
      await tap(find.text('Delete'));
      expect(find.text('Growth'), findsNothing);
      expect(tcs, findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    },
  );
}
