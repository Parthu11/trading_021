import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/features/holdings/presentation/portfolio_providers.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';
import 'package:trading_021/features/trading/domain/trading.dart';
import 'package:trading_021/features/trading/presentation/trading_providers.dart';

import '../support/manual_market.dart';

void main() {
  test('publishes coherent live totals and notifies the ordering only at a crossing', () async {
    const reliance = StockSymbol.reliance;
    const tcs = StockSymbol.tcs;
    final market = ManualMarket();
    addTearDown(market.close);
    final holdings = [
      (symbol: tcs, quantity: 5, basisPaise: tcs.openPaise * 5 - 100),
      (symbol: reliance, quantity: 3, basisPaise: reliance.openPaise * 3 - 50),
    ];
    final container = ProviderContainer.test(
      overrides: [
        marketFeedProvider.overrideWithValue(market),
        accountProvider.overrideWith(
          (_) => Stream.value(AccountSnapshot(20000, holdings)),
        ),
      ],
    );
    container.listen(accountProvider, (_, _) {});
    await container.read(accountProvider.future);

    var orderChanges = 0;
    var tcsChanges = 0;
    final order = container.listen(
      holdingOrderProvider,
      (_, _) => orderChanges++,
    );
    final tcsRow = container.listen(
      holdingMetricsProvider(tcs),
      (_, _) => tcsChanges++,
    );
    final relianceRow = container.listen(
      holdingMetricsProvider(reliance),
      (_, _) {},
    );
    final totals = container.listen(portfolioTotalsProvider, (_, _) {});
    expect(order.read().symbols, [tcs, reliance]);

    void coherent() {
      final a = relianceRow.read()!;
      final b = tcsRow.read()!;
      expect(totals.read()!.currentPaise, a.currentPaise + b.currentPaise);
      expect(totals.read()!.pnlPaise, a.pnlPaise + b.pnlPaise);
      expect(
        container.read(portfolioProvider).requireValue.revision,
        market.current.revision,
      );
    }

    market.emit(reliance, reliance.openPaise + 10);
    await container.pump();
    coherent();
    expect(orderChanges, 0);
    market.emit(reliance, reliance.openPaise + 20);
    await container.pump();
    coherent();
    expect(order.read().symbols, [reliance, tcs]);
    expect(orderChanges, 1);
    expect(tcsChanges, 0);
    market.emit(StockSymbol.itc, StockSymbol.itc.openPaise + 1);
    await container.pump();
    coherent();
    expect(orderChanges, 1);
    expect(tcsChanges, 0);
  });
}
