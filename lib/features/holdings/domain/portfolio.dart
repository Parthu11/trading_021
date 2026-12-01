import '../../../core/money/money.dart';
import '../../market/domain/quote.dart';
import '../../market/domain/stock.dart';
import '../../trading/domain/trading.dart';

typedef HoldingMetrics = ({
  StockSymbol symbol,
  int quantity,
  int averagePaise,
  int investedPaise,
  int pricePaise,
  int currentPaise,
  int pnlPaise,
  int pnlHundredths,
});

typedef PortfolioTotals = ({
  int investedPaise,
  int currentPaise,
  int pnlPaise,
  int pnlHundredths,
});

enum HoldingsSort {
  profit('P&L'),
  symbol('Symbol'),
  value('Current value');

  const HoldingsSort(this.label);
  final String label;
}

final class PortfolioSnapshot {
  PortfolioSnapshot._(
    this.revision,
    Map<StockSymbol, HoldingMetrics> rows,
    this.totals,
  ) : rows = Map.unmodifiable(rows);

  final int revision;
  final Map<StockSymbol, HoldingMetrics> rows;
  final PortfolioTotals totals;

  List<StockSymbol> orderedBy(HoldingsSort sort) {
    final sorted = rows.values.toList()
      ..sort((a, b) {
        final difference = switch (sort) {
          HoldingsSort.profit => b.pnlPaise.compareTo(a.pnlPaise),
          HoldingsSort.symbol => 0,
          HoldingsSort.value => b.currentPaise.compareTo(a.currentPaise),
        };
        return difference == 0
            ? a.symbol.ticker.compareTo(b.symbol.ticker)
            : difference;
      });
    return sorted.map((row) => row.symbol).toList();
  }
}

PortfolioSnapshot calculatePortfolio(
  MarketSnapshot market,
  Iterable<Holding> holdings,
) {
  var invested = 0;
  var current = 0;
  final rows = <StockSymbol, HoldingMetrics>{};

  for (final holding in holdings) {
    final quote = market[holding.symbol];
    final value = holding.quantity * quote.pricePaise;
    final pnl = value - holding.basisPaise;
    rows[holding.symbol] = (
      symbol: holding.symbol,
      quantity: holding.quantity,
      averagePaise: roundRatio(holding.basisPaise, holding.quantity),
      investedPaise: holding.basisPaise,
      pricePaise: quote.pricePaise,
      currentPaise: value,
      pnlPaise: pnl,
      pnlHundredths: percentageHundredths(pnl, holding.basisPaise),
    );
    invested += holding.basisPaise;
    current += value;
  }

  final pnl = current - invested;
  return PortfolioSnapshot._(market.revision, rows, (
    investedPaise: invested,
    currentPaise: current,
    pnlPaise: pnl,
    pnlHundredths: percentageHundredths(pnl, invested),
  ));
}
