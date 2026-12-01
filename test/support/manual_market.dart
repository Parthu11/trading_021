import 'dart:async';

import 'package:trading_021/features/market/domain/quote.dart';
import 'package:trading_021/features/market/domain/stock.dart';

final class ManualMarket implements MarketFeed {
  final _controller = StreamController<MarketSnapshot>.broadcast(sync: true);

  @override
  MarketSnapshot current = MarketSnapshot.open(DateTime.utc(2026));

  @override
  Stream<MarketSnapshot> get snapshots => _controller.stream;

  MarketRate rate = MarketRate.normal;
  bool active = true;

  @override
  void setRate(MarketRate rate) => this.rate = rate;

  @override
  void setActive(bool active) => this.active = active;

  void emit(StockSymbol symbol, int pricePaise) {
    final market = current.apply((
      symbol: symbol,
      pricePaise: pricePaise,
      timestamp: DateTime.utc(2026),
    ));
    if (identical(market, current)) return;
    current = market;
    _controller.add(market);
  }

  Future<void> close() => _controller.close();
}
