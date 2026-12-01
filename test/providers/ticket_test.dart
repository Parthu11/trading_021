import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';
import 'package:trading_021/features/trading/data/sqlite_trading.dart';
import 'package:trading_021/features/trading/domain/trading.dart';
import 'package:trading_021/features/trading/presentation/ticket_controller.dart';
import 'package:trading_021/features/trading/presentation/trading_providers.dart';

import '../support/manual_market.dart';

void main() {
  test(
    'captures the newest quote before storage and blocks double submission',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final market = ManualMarket();
      addTearDown(db.close);
      addTearDown(market.close);
      final store = _DelayedTrading(SqliteTrading(db));
      final now = DateTime.utc(2026, 12, 1);
      final container = ProviderContainer.test(
        overrides: [
          marketFeedProvider.overrideWithValue(market),
          tradingRepositoryProvider.overrideWithValue(store),
          ticketClockProvider.overrideWithValue(() => now),
        ],
      );
      const stock = StockSymbol.itc;
      final provider = ticketProvider((
        symbol: stock,
        initialSide: TradeSide.buy,
      ));
      container.listen(provider, (_, _) {});
      final controller = container.read(provider.notifier);
      controller.setQuantity('3');
      market.emit(stock, 10);
      final pending = controller.submit();
      expect(container.read(provider).saving, true);
      expect(await controller.submit(), isNull);
      market.emit(stock, 12);
      store.release.complete();
      final order = (await pending)!;
      expect(order.pricePaise, 10);
      expect(order.valuePaise, 30);
      expect(order.filledAt, now);
      expect(await controller.submit(), isNull);
      expect(store.requests, 1);
      expect(await store.watchOrders().first, [order]);
    },
  );
}

class _DelayedTrading implements TradingRepository {
  _DelayedTrading(this.delegate);

  final TradingRepository delegate;
  final release = Completer<void>();
  int requests = 0;

  @override
  Future<TradeOrder> execute(TradeRequest request) async {
    requests++;
    await release.future;
    return delegate.execute(request);
  }

  @override
  Future<TradeOrder?> findOrder(int id) => delegate.findOrder(id);

  @override
  Stream<AccountSnapshot> watchAccount() => delegate.watchAccount();

  @override
  Stream<List<TradeOrder>> watchOrders() => delegate.watchOrders();
}
