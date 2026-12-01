import '../../../core/money/money.dart';
import 'stock.dart';

typedef Quote = ({
  StockSymbol symbol,
  int pricePaise,
  int referenceClosePaise,
  int previousTickPaise,
  int sequence,
  DateTime timestamp,
});

extension QuoteMovement on Quote {
  int get changePaise => pricePaise - referenceClosePaise;
  int get changeHundredths =>
      percentageHundredths(changePaise, referenceClosePaise);
  int get tickDirection => (pricePaise - previousTickPaise).sign;
}

typedef MarketTick = ({StockSymbol symbol, int pricePaise, DateTime timestamp});

final class MarketSnapshot {
  MarketSnapshot._(this.revision, Map<StockSymbol, Quote> quotes)
    : _quotes = Map.unmodifiable(quotes);

  factory MarketSnapshot.open(DateTime timestamp) => MarketSnapshot._(0, {
    for (final stock in StockSymbol.values)
      stock: (
        symbol: stock,
        pricePaise: stock.openPaise,
        referenceClosePaise: stock.referencePaise,
        previousTickPaise: stock.openPaise,
        sequence: 0,
        timestamp: timestamp,
      ),
  });

  final int revision;
  final Map<StockSymbol, Quote> _quotes;

  Quote operator [](StockSymbol symbol) => _quotes[symbol]!;

  MarketSnapshot apply(MarketTick tick) {
    final previous = this[tick.symbol];
    if (tick.pricePaise == previous.pricePaise) return this;
    final next = revision + 1;
    return MarketSnapshot._(next, {
      ..._quotes,
      tick.symbol: (
        symbol: tick.symbol,
        pricePaise: tick.pricePaise,
        referenceClosePaise: previous.referenceClosePaise,
        previousTickPaise: previous.pricePaise,
        sequence: next,
        timestamp: tick.timestamp,
      ),
    });
  }
}

enum MarketRate {
  normal('Normal', 1),
  stress('Stress', 6);

  const MarketRate(this.label, this.perStock);
  final String label;
  final int perStock;

  Duration get interval => Duration(
    microseconds:
        Duration.microsecondsPerSecond ~/
        (perStock * StockSymbol.values.length),
  );
}

abstract interface class MarketFeed {
  MarketSnapshot get current;
  Stream<MarketSnapshot> get snapshots;

  void setRate(MarketRate rate);
  void setActive(bool active);
}
