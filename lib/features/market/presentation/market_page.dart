import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/trading_theme.dart';
import '../../../core/widgets/screen_widgets.dart';
import '../domain/quote.dart';
import '../domain/stock.dart';
import 'market_providers.dart';
import 'quote_row.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: const PageStorageKey('market-scroll'),
    slivers: [
      const SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 2),
        sliver: SliverToBoxAdapter(child: _MarketHeader()),
      ),
      const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverToBoxAdapter(child: MarketColumnLabels()),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        sliver: SliverList.separated(
          itemCount: StockSymbol.values.length,
          addRepaintBoundaries: false,
          itemBuilder: (_, index) {
            final stock = StockSymbol.values[index];
            return Material(
              color: Colors.white,
              child: QuoteRow(
                key: ValueKey(stock),
                symbol: stock,
                flashOnTick: true,
                marketColumns: true,
                onTap: () => context.push(ticketLocation(stock)),
              ),
            );
          },
          separatorBuilder: (_, _) => const Divider(),
        ),
      ),
    ],
  );
}

class _MarketHeader extends ConsumerWidget {
  const _MarketHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(marketRateProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ScreenTitle('Live Market'),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: TradingColors.greenWash,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, color: TradingColors.green, size: 8),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Simulated market',
                          style: TextStyle(
                            color: TradingColors.green,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<MarketRate>(
                tooltip: 'Change tick rate',
                initialValue: rate,
                onSelected: ref.read(marketRateProvider.notifier).changeRate,
                itemBuilder: (_) => [
                  for (final rate in MarketRate.values)
                    PopupMenuItem(
                      value: rate,
                      child: Text(
                        '${rate.label} · ${rate.perStock} ticks/s per stock',
                      ),
                    ),
                  if (kDebugMode)
                    PopupMenuItem(
                      enabled: false,
                      child: Text(
                        '${ref.read(marketFeedProvider).current.revision} simulated ticks',
                      ),
                    ),
                ],
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Align(
                    widthFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: TradingColors.blueWash,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 7,
                          horizontal: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'Tick rate: ${rate.perStock}/s',
                                style: const TextStyle(
                                  color: TradingColors.navy,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.expand_more, size: 17),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
