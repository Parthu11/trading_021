import 'dart:async';
import 'dart:math';

import '../domain/quote.dart';
import '../domain/stock.dart';

final class SimulatedMarket implements MarketFeed {
  SimulatedMarket({Random? random, DateTime Function()? clock})
    : _random = random ?? Random(),
      _clock = clock ?? DateTime.now {
    _current = MarketSnapshot.open(_clock());
    _schedule();
  }

  final Random _random;
  final DateTime Function() _clock;
  final _updates = StreamController<MarketSnapshot>.broadcast(sync: true);
  late MarketSnapshot _current;
  Timer? _timer;
  MarketRate _rate = MarketRate.normal;
  bool _active = true;
  int _cursor = 0;

  @override
  MarketSnapshot get current => _current;

  @override
  Stream<MarketSnapshot> get snapshots => _updates.stream;

  @override
  void setRate(MarketRate rate) {
    if (_rate == rate) return;
    _rate = rate;
    _schedule();
  }

  @override
  void setActive(bool active) {
    if (_active == active) return;
    _active = active;
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = _active ? Timer.periodic(_rate.interval, (_) => _tick()) : null;
  }

  void _tick() {
    final symbol = StockSymbol.values[_cursor];
    _cursor = (_cursor + 1) % StockSymbol.values.length;
    final span = max(1, symbol.openPaise ~/ 3500);
    final step = _random.nextInt(span) + 1;
    final price = _current[symbol].pricePaise;
    final floor = symbol.openPaise * 8 ~/ 10;
    final ceiling = symbol.openPaise * 12 ~/ 10;
    final proposed = price + (_random.nextBool() ? step : -step);
    // Reflect at the bounds to keep moving even at the edge of the range.
    final next = proposed < floor || proposed > ceiling
        ? price * 2 - proposed
        : proposed;
    _current = _current.apply((
      symbol: symbol,
      pricePaise: next,
      timestamp: _clock(),
    ));
    _updates.add(_current);
  }

  void dispose() {
    _timer?.cancel();
    unawaited(_updates.close());
  }
}
