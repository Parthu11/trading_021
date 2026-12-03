import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/app/theme/trading_theme.dart';
import 'package:trading_021/core/money/money.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';
import 'package:trading_021/features/market/presentation/quote_row.dart';

import '../support/manual_market.dart';

void main() {
  testWidgets('only the price flashes, and unrelated rows skip builds', (
    tester,
  ) async {
    final market = ManualMarket();
    addTearDown(market.close);
    final builds = <StockSymbol, int>{};
    await tester.pumpWidget(
      ProviderScope(
        overrides: [marketFeedProvider.overrideWithValue(market)],
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                _BuildCounter(symbol: StockSymbol.reliance, builds: builds),
                _BuildCounter(symbol: StockSymbol.tcs, builds: builds),
              ],
            ),
          ),
        ),
      ),
    );

    const stock = StockSymbol.reliance;
    final flash = find.byKey(const ValueKey('flash-RELIANCE'));
    Color? color() =>
        (tester.widget<DecoratedBox>(flash).decoration as BoxDecoration).color;
    expect(color(), Colors.transparent);
    expect(
      tester.getSize(flash).width,
      lessThan(tester.getSize(find.byType(_BuildCounter).first).width),
    );
    expect(
      find.descendant(of: flash, matching: find.text('RELIANCE')),
      findsNothing,
    );
    market.emit(stock, stock.openPaise + 100);
    await tester.pump();
    expect(color(), TradingColors.greenWash);
    final lastTick = find.byKey(const ValueKey('tick-direction-RELIANCE'));
    expect(tester.widget<Icon>(lastTick).icon, Icons.arrow_drop_up_rounded);
    market.emit(stock, stock.openPaise + 50);
    await tester.pump();
    expect(color(), TradingColors.redWash);
    expect(tester.widget<Icon>(lastTick).icon, Icons.arrow_drop_down_rounded);
    expect(find.text('+22.90'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(color(), Colors.transparent);
    expect(builds, {StockSymbol.reliance: 3, StockSymbol.tcs: 1});
  });

  testWidgets('reduced motion keeps the quote live without a tick flash', (
    tester,
  ) async {
    final market = ManualMarket();
    addTearDown(market.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [marketFeedProvider.overrideWithValue(market)],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(
            body: QuoteRow(symbol: StockSymbol.reliance, flashOnTick: true),
          ),
        ),
      ),
    );
    const price = 295490;
    market.emit(StockSymbol.reliance, price);
    await tester.pump();
    expect(find.text(formatPaise(price)), findsOneWidget);
    expect(
      (tester
                  .widget<DecoratedBox>(
                    find.byKey(const ValueKey('flash-RELIANCE')),
                  )
                  .decoration
              as BoxDecoration)
          .color,
      Colors.transparent,
    );
    expect(find.byKey(const ValueKey('tick-direction-RELIANCE')), findsNothing);
  });
}

class _BuildCounter extends QuoteRow {
  const _BuildCounter({required super.symbol, required this.builds})
    : super(flashOnTick: true, marketColumns: true);

  final Map<StockSymbol, int> builds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    builds.update(symbol, (count) => count + 1, ifAbsent: () => 1);
    return super.build(context, ref);
  }
}
