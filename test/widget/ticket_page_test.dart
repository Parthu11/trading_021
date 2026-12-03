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
import 'package:trading_021/features/watchlists/data/sqlite_watchlists.dart';

import '../support/manual_market.dart';

void main() {
  testWidgets(
    'shows a live estimate, rejects invalid orders and confirms the committed fill',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final market = ManualMarket();
      addTearDown(market.close);
      const reliance = StockSymbol.reliance;
      await tester.runAsync(() async {
        final lists = SqliteWatchlists(db);
        final favorites = (await lists.watchLists().first).single;
        await lists.add(favorites.id, reliance);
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
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.text('RELIANCE'));
      expect(find.text('Buy / Sell'), findsOneWidget);
      final quantity = find.byKey(const ValueKey('order-quantity'));
      final projected = find.byKey(const ValueKey('order-projection'));
      final submit = find.byKey(const ValueKey('submit-order'));

      await tester.enterText(quantity, '3');
      await tester.pump();
      const price = 295700;
      market.emit(reliance, price);
      await tester.pumpAndSettle();
      expect(find.text(formatPaise(price)), findsOneWidget);
      expect(tester.widget<Text>(projected).data, formatPaise(3 * price));

      await tester.enterText(quantity, '1.5');
      await tap(submit);
      expect(find.textContaining('Enter a whole quantity'), findsOneWidget);
      await tester.enterText(quantity, '1000000');
      await tap(submit);
      expect(
        find.textContaining('Insufficient wallet balance'),
        findsOneWidget,
      );
      await tap(find.widgetWithText(FilledButton, 'Sell'));
      await tester.enterText(quantity, '3');
      await tap(submit);
      expect(
        find.textContaining('You do not hold enough shares'),
        findsOneWidget,
      );
      await tap(find.widgetWithText(FilledButton, 'Buy'));
      await db.customStatement(
        "CREATE TEMP TRIGGER block_fill BEFORE INSERT ON orders "
        "BEGIN SELECT RAISE(ABORT, 'test write failure'); END",
      );
      await tap(submit);
      expect(
        find.text('Could not save the order. Please try again.'),
        findsOneWidget,
      );
      expect(find.text(formatPaise(initialWalletPaise)), findsOneWidget);
      expect(find.text('Order filled'), findsNothing);
      expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
      await db.customStatement('DROP TRIGGER block_fill');
      await tap(submit);

      expect(find.text('Order filled'), findsOneWidget);
      expect(find.text('Buy RELIANCE'), findsOneWidget);
      expect(find.text(formatPaise(price * 3)), findsOneWidget);
      expect(
        find.text(formatPaise(initialWalletPaise - price * 3)),
        findsOneWidget,
      );
      market.emit(reliance, price + 10);
      await tester.pumpAndSettle();
      expect(find.text(formatPaise(price)), findsOneWidget);
      await tap(find.byType(BackButton));
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      expect(find.text(formatPaise(price + 10)), findsOneWidget);
      await tap(find.byTooltip('Order history'));
      expect(find.text('Buy RELIANCE'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    },
  );
}
