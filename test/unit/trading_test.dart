import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/core/money/money.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/trading/data/sqlite_trading.dart';
import 'package:trading_021/features/trading/domain/execute_trade.dart';
import 'package:trading_021/features/trading/domain/trading.dart';

void main() {
  const stock = StockSymbol.reliance;
  final timestamp = DateTime.utc(2026, 12, 1);

  TradeRequest request(
    int quantity,
    int price, {
    TradeSide side = TradeSide.buy,
    StockSymbol symbol = stock,
  }) => (
    symbol: symbol,
    side: side,
    quantity: quantity,
    pricePaise: price,
    filledAt: timestamp,
  );

  test('charges exact cents when the order equals cash and rejects invalid requests', () {
    final buy = executeTrade(request(3, 10), 30, null);
    expect(buy.balancePaise, 0);
    expect(buy.valuePaise, 30);
    expect(buy.holding!.basisPaise, 30);
    for (final amount in [0, -1, maxQuantity + 1]) {
      expect(
        () => executeTrade(request(amount, 10), 30, null),
        throwsA(TradeRejection.invalidQuantity),
      );
    }
    expect(
      () => executeTrade(request(3, 10), 29, null),
      throwsA(TradeRejection.insufficientCash),
    );
    expect(
      () => executeTrade(request(1, 0), 30, null),
      throwsA(TradeRejection.invalidQuote),
    );
    expect(
      () => executeTrade(request(1, 10, side: TradeSide.sell), 0, null),
      throwsA(TradeRejection.insufficientShares),
    );
  });

  test(
    'multiple purchases and partial sales preserve precise residual basis',
    () {
      final first = executeTrade(request(2, 10), 100, null);
      final second = executeTrade(
        request(1, 12),
        first.balancePaise,
        first.holding,
      );
      expect(second.holding, (symbol: stock, quantity: 3, basisPaise: 32));
      expect(roundRatio(second.holding!.basisPaise, 3), 11);
      final partial = executeTrade(
        request(1, 15, side: TradeSide.sell),
        second.balancePaise,
        second.holding,
      );
      expect(partial.holding, (symbol: stock, quantity: 2, basisPaise: 21));
      expect(partial.balancePaise, 83);
      final exit = executeTrade(
        request(2, 20, side: TradeSide.sell),
        partial.balancePaise,
        partial.holding,
      );
      expect(exit.holding, isNull);
      expect(exit.balancePaise, 123);
    },
  );

  test('large positions use bounded arithmetic for pro-rata cost', () {
    final buy = executeTrade(
      request(maxQuantity, maxQuotePaise),
      maxWalletPaise,
      null,
    );
    final sell = executeTrade(
      request(maxQuantity - 1, maxQuotePaise, side: TradeSide.sell),
      buy.balancePaise,
      buy.holding,
    );
    expect(sell.holding!.basisPaise, maxQuotePaise);
    expect(sell.balancePaise, maxWalletPaise - maxQuotePaise);
    expect(
      () => executeTrade(request(1, 1), buy.balancePaise, buy.holding),
      throwsA(TradeRejection.positionLimit),
    );
  });

  test(
    'rolls back wallet and holdings if order insertion fails, then retries',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = SqliteTrading(db);
      await db.initialize();
      await db.customStatement(
        "CREATE TEMP TRIGGER reject_order BEFORE INSERT ON orders BEGIN SELECT RAISE(ABORT, 'injected failure'); END",
      );
      await expectLater(
        repository.execute(request(3, 10)),
        throwsA(isA<Exception>()),
      );
      var account = await repository.watchAccount().first;
      expect(account.balancePaise, initialWalletPaise);
      expect(account.holdings, isEmpty);
      expect(await repository.watchOrders().first, isEmpty);
      await db.customStatement('DROP TRIGGER reject_order');
      final order = await repository.execute(request(3, 10));
      expect(order.valuePaise, 30);
      account = await repository.watchAccount().first;
      expect(account.holdings[stock]!.basisPaise, 30);
      expect(account.balancePaise, initialWalletPaise - 30);
    },
  );

  test('serializes competing buys against one wallet balance', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = SqliteTrading(db);
    await db
        .update(db.wallets)
        .write(const WalletsCompanion(balance: Value(30)));
    final results = await Future.wait([
      for (final symbol in [stock, StockSymbol.itc])
        repository
            .execute(request(3, 10, symbol: symbol))
            .then<Object>((order) => order, onError: (Object error) => error),
    ]);
    expect(results.whereType<TradeOrder>(), hasLength(1));
    expect(
      results.whereType<TradeRejection>().single,
      TradeRejection.insufficientCash,
    );
    final account = await repository.watchAccount().first;
    expect(account.holdings.length, 1);
    expect(account.balancePaise, 0);
    expect(await repository.watchOrders().first, hasLength(1));
  });

  test('reopening restores exact wallet, holdings and order history', () async {
    final directory = await Directory.systemTemp.createTemp('trading_orders');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/state.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    var repository = SqliteTrading(db);
    await repository.execute(request(2, 10));
    await repository.execute(request(1, 12));
    final sale = await repository.execute(request(1, 15, side: TradeSide.sell));
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    repository = SqliteTrading(db);
    final account = await repository.watchAccount().first;
    expect(account.balancePaise, initialWalletPaise - 17);
    expect(account.holdings[stock], (
      symbol: stock,
      quantity: 2,
      basisPaise: 21,
    ));
    expect(await repository.findOrder(sale.id), sale);
    expect((await repository.watchOrders().first).map((order) => order.id), [
      3,
      2,
      1,
    ]);
    await repository.execute(request(2, 20, side: TradeSide.sell));
    expect((await repository.watchAccount().first).holdings, isEmpty);
  });
}
