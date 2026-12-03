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

enum HoldingsFilter {
  all('All'),
  gainers('Gainers'),
  losers('Losers');

  const HoldingsFilter(this.label);

  final String label;

  bool includes(int pnlPaise) => switch (this) {
    all => true,
    gainers => pnlPaise > 0,
    losers => pnlPaise < 0,
  };
}

final holdingsFilterProvider =
    NotifierProvider<HoldingsFilterController, HoldingsFilter>(
      HoldingsFilterController.new,
    );

class HoldingsFilterController extends Notifier<HoldingsFilter> {
  @override
  HoldingsFilter build() => HoldingsFilter.all;

  void select(HoldingsFilter filter) => state = filter;
}

final holdingsFilterCountsProvider = Provider((ref) {
  return ref.watch(
    portfolioProvider.select((account) {
      final rows = account.asData?.value.rows;
      var gainers = 0;
      var losers = 0;
      for (final row in rows?.values ?? const <HoldingMetrics>[]) {
        if (row.pnlPaise > 0) gainers++;
        if (row.pnlPaise < 0) losers++;
      }
      return (all: rows?.length ?? 0, gainers: gainers, losers: losers);
    }),
  );
});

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
  final filter = ref.watch(holdingsFilterProvider);
  if (portfolio == null) return HoldingOrder(const []);
  return HoldingOrder(
    portfolio
        .orderedBy(sort)
        .where((symbol) => filter.includes(portfolio.rows[symbol]!.pnlPaise)),
  );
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
