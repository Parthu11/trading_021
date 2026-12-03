import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../market/domain/stock.dart';
import '../../market/presentation/market_providers.dart';
import '../../trading/presentation/trading_providers.dart';
import '../domain/portfolio.dart';

final portfolioProvider = Provider<AsyncValue<PortfolioSnapshot>>((ref) {
  final account = ref.watch(accountProvider);
  return account.whenData((value) {
    final market = ref.watch(marketSnapshotProvider);
    return calculatePortfolio(market, value.holdings.values);
  });
});

final holdingsSortProvider =
    NotifierProvider<HoldingsSortController, HoldingsSort>(
      HoldingsSortController.new,
    );

class HoldingsSortController extends Notifier<HoldingsSort> {
  @override
  HoldingsSort build() => HoldingsSort.profit;

  void changeSort(HoldingsSort sort) => state = sort;
}

final holdingMetricsProvider = Provider.autoDispose
    .family<HoldingMetrics?, StockSymbol>(
      (ref, stock) => ref.watch(
        portfolioProvider.select((value) => value.asData?.value.rows[stock]),
      ),
    );

final portfolioTotalsProvider = Provider<PortfolioTotals?>(
  (ref) => ref.watch(
    portfolioProvider.select((value) => value.asData?.value.totals),
  ),
);

final holdingOrderProvider = Provider<HoldingOrder>((ref) {
  final portfolio = ref.watch(portfolioProvider).asData?.value;
  final sort = ref.watch(holdingsSortProvider);
  return HoldingOrder(portfolio?.orderedBy(sort) ?? const []);
});

/// Value equality lets the sliver keep its children when quotes do not change order.
@immutable
final class HoldingOrder {
  HoldingOrder(Iterable<StockSymbol> symbols)
    : symbols = List.unmodifiable(symbols);

  final List<StockSymbol> symbols;

  @override
  bool operator ==(Object other) =>
      other is HoldingOrder && listEquals(symbols, other.symbols);

  @override
  int get hashCode => Object.hashAll(symbols);
}
