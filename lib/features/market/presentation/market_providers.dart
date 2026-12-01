import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/simulated_market.dart';
import '../domain/quote.dart';
import '../domain/stock.dart';

final marketFeedProvider = Provider<MarketFeed>((ref) {
  final feed = SimulatedMarket();
  ref.onDispose(feed.dispose);
  return feed;
});

final marketSnapshotProvider =
    NotifierProvider<MarketController, MarketSnapshot>(MarketController.new);

final quoteProvider = Provider.autoDispose.family<Quote, StockSymbol>(
  (ref, symbol) =>
      ref.watch(marketSnapshotProvider.select((market) => market[symbol])),
);

final marketRateProvider = NotifierProvider<MarketRateController, MarketRate>(
  MarketRateController.new,
);

class MarketController extends Notifier<MarketSnapshot> {
  @override
  MarketSnapshot build() {
    final feed = ref.watch(marketFeedProvider);
    final subscription = feed.snapshots.listen((market) => state = market);
    ref.onDispose(() => unawaited(subscription.cancel()));
    return feed.current;
  }
}

class MarketRateController extends Notifier<MarketRate> {
  @override
  MarketRate build() => MarketRate.normal;

  void changeRate(MarketRate rate) {
    ref.read(marketFeedProvider).setRate(rate);
    state = rate;
  }
}
