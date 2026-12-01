import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/app/app.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/core/database/database_providers.dart';
import 'package:trading_021/features/holdings/domain/portfolio.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';
import 'package:trading_021/features/trading/data/sqlite_trading.dart';
import 'package:trading_021/features/trading/domain/trading.dart';
import 'package:trading_021/features/watchlists/data/sqlite_watchlists.dart';

import '../support/manual_market.dart';

void main() {
  testWidgets(
    'small layout accepts keyboard input and exposes labeled controls',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final db = AppDatabase(NativeDatabase.memory());
      final market = ManualMarket();
      addTearDown(market.close);
      await tester.runAsync(() async {
        final watchlists = SqliteWatchlists(db);
        await watchlists.add(
          (await watchlists.watchLists().first).single.id,
          StockSymbol.reliance,
        );
        await SqliteTrading(db).execute((
          symbol: StockSymbol.reliance,
          side: TradeSide.buy,
          quantity: 100,
          pricePaise: 295470,
          filledAt: DateTime.utc(2026),
        ));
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

      Future<void> reveal(Finder target, Finder scrollable) async {
        for (
          var step = 0;
          step < 10 && target.hitTestable().evaluate().isEmpty;
          step++
        ) {
          await tester.drag(scrollable, const Offset(0, -155));
          await tester.pumpAndSettle();
        }
        expect(target.hitTestable(), findsOneWidget);
      }

      Future<void> checkAccessibility({bool includeTargets = false}) async {
        final semantics = tester.ensureSemantics();
        try {
          if (includeTargets) {
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
          }
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        } finally {
          semantics.dispose();
        }
      }

      await checkAccessibility(includeTargets: true);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Market'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await checkAccessibility();
      await tester.tap(find.widgetWithText(NavigationDestination, 'Holdings'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await checkAccessibility();
      final sort = find.byTooltip('Sort holdings');
      final holdingsScroll = find
          .descendant(
            of: find.byKey(const PageStorageKey('holdings-scroll')),
            matching: find.byType(Scrollable),
          )
          .first;
      await reveal(sort, holdingsScroll);
      await tester.tap(sort);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(PopupMenuItem<HoldingsSort>, 'Current value'),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final holding = find.byKey(const ValueKey(StockSymbol.reliance));
      await reveal(holding, holdingsScroll);
      await tester.tap(holding);
      await tester.pumpAndSettle();
      await checkAccessibility();
      final quantity = find.byKey(const ValueKey('order-quantity'));
      final scrollable = find
          .descendant(
            of: find.byKey(const ValueKey('ticket-scroll')),
            matching: find.byType(Scrollable),
          )
          .first;
      await reveal(quantity, scrollable);
      await tester.showKeyboard(quantity);
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      await tester.pumpAndSettle();
      await tester.enterText(quantity, '0');
      final submit = find.byKey(const ValueKey('submit-order'));
      await reveal(submit, scrollable);
      await tester.tap(submit);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.textContaining('Enter a whole quantity'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    },
  );

  testWidgets(
    'startup reports storage failure and retries using a fresh connection',
    (tester) async {
      final unavailable = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(
        () async => (unavailable.delete(unavailable.wallets)).go(),
      );
      late AppDatabase database;
      final market = ManualMarket();
      addTearDown(market.close);
      var attempts = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWith(
              (_) => ++attempts == 1
                  ? unavailable
                  : database = AppDatabase(NativeDatabase.memory()),
            ),
            marketFeedProvider.overrideWithValue(market),
          ],
          child: const TradingApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Local storage could not be opened.'), findsOneWidget);
      await tester.runAsync(unavailable.close);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('No stocks in this list'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(database.close);
    },
  );
}
