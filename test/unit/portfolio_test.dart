import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/core/money/money.dart';
import 'package:trading_021/features/holdings/domain/portfolio.dart';
import 'package:trading_021/features/market/domain/quote.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/trading/domain/trading.dart';

void main() {
  test('all ten aggregate exactly, including non-divisible average cost', () {
    final market = MarketSnapshot.open(DateTime.utc(2026));
    final holdings = [
      for (final (index, stock) in StockSymbol.values.indexed)
        (
          symbol: stock,
          quantity: index + 2,
          basisPaise: stock.openPaise * (index + 2) + (100 * index - 1),
        ),
    ];
    final snapshot = calculatePortfolio(market, holdings);
    expect(snapshot.rows, hasLength(10));
    final totalCost = holdings.fold<int>(0, (sum, row) => sum + row.basisPaise);
    final totalValue = snapshot.rows.values.fold<int>(
      0,
      (sum, row) => sum + row.currentPaise,
    );
    expect(snapshot.totals, (
      investedPaise: totalCost,
      currentPaise: totalValue,
      pnlPaise: totalValue - totalCost,
      pnlHundredths: percentageHundredths(totalValue - totalCost, totalCost),
    ));
    final row = snapshot.rows[StockSymbol.reliance]!;
    expect(row.averagePaise, StockSymbol.reliance.openPaise);
    expect(row.investedPaise, (row.averagePaise * row.quantity) - 1);
    expect(row.pnlPaise, 1);

    final empty = calculatePortfolio(market, const <Holding>[]);
    expect(empty.rows, isEmpty);
    expect(empty.totals, (
      investedPaise: 0,
      currentPaise: 0,
      pnlPaise: 0,
      pnlHundredths: 0,
    ));
  });

  test('sorts descending by rupee P&L or value, and uses symbol for ties', () {
    final time = DateTime.utc(2026);
    const infy = StockSymbol.infy;
    const tcs = StockSymbol.tcs;
    const axis = StockSymbol.axisBank;
    var market = MarketSnapshot.open(time);
    for (final stock in [infy, tcs, axis]) {
      market = market.apply((symbol: stock, pricePaise: 100, timestamp: time));
    }
    final snapshot = calculatePortfolio(market, const [
      (symbol: tcs, quantity: 2, basisPaise: 180),
      (symbol: infy, quantity: 1, basisPaise: 80),
      (symbol: axis, quantity: 2, basisPaise: 250),
    ]);
    expect(snapshot.orderedBy(HoldingsSort.profit), [infy, tcs, axis]);
    expect(snapshot.orderedBy(HoldingsSort.symbol), [axis, infy, tcs]);
    expect(snapshot.orderedBy(HoldingsSort.value), [axis, tcs, infy]);
  });
}
