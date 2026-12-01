import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/features/market/data/simulated_market.dart';
import 'package:trading_021/features/market/domain/quote.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';

import '../support/manual_market.dart';

void main() {
  test(
    'all consumers share the quote and only the changed symbol is notified',
    () async {
      final feed = ManualMarket();
      final container = ProviderContainer.test(
        overrides: [marketFeedProvider.overrideWithValue(feed)],
      );
      const reliance = StockSymbol.reliance;
      const tcs = StockSymbol.tcs;
      final calls = <Quote>[];
      final first = container.listen(
        quoteProvider(reliance),
        (_, quote) => calls.add(quote),
      );
      final second = container.listen(quoteProvider(reliance), (_, _) {});
      var tcsCalls = 0;
      container.listen(quoteProvider(tcs), (_, _) => tcsCalls++);
      feed.emit(reliance, reliance.openPaise - 1);
      feed.emit(reliance, reliance.openPaise - 1);
      await container.pump();
      expect(calls, hasLength(1));
      expect(first.read(), second.read());
      expect(first.read().tickDirection, -1);
      expect(first.read().changePaise, greaterThan(0));
      expect(tcsCalls, 0);
      first.close();
      second.close();
      await container.pump();
      feed.emit(reliance, reliance.openPaise + 5);
      expect(
        container.read(quoteProvider(reliance)).pricePaise,
        reliance.openPaise + 5,
      );
      await feed.close();
    },
  );

  testWidgets(
    'one timer covers each stock in normal and stress modes and stops on pause/dispose',
    (tester) async {
      final feed = SimulatedMarket(
        random: Random(21),
        clock: () => DateTime.utc(2026),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(feed.current.revision, 10);
      expect(
        StockSymbol.values.map((symbol) => feed.current[symbol].sequence),
        List.generate(10, (i) => i + 1),
      );
      feed.setRate(MarketRate.stress);
      feed.setRate(MarketRate.stress);
      await tester.pump(const Duration(seconds: 1));
      expect(feed.current.revision, inInclusiveRange(70, 72));
      for (final stock in StockSymbol.values) {
        expect(feed.current[stock].sequence, greaterThanOrEqualTo(61));
        expect(feed.current[stock].pricePaise, greaterThan(0));
      }
      feed.setActive(false);
      final paused = feed.current.revision;
      await tester.pump(const Duration(seconds: 1));
      expect(feed.current.revision, paused);
      feed.setActive(true);
      await tester.pump(const Duration(seconds: 1));
      expect(feed.current.revision - paused, inInclusiveRange(60, 62));
      feed.dispose();
      final stopped = feed.current.revision;
      await tester.pump(const Duration(seconds: 1));
      expect(feed.current.revision, stopped);
    },
  );
}
