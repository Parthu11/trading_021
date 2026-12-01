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
        padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
        sliver: SliverToBoxAdapter(child: _MarketHeader()),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: StockSymbol.values.length,
          addRepaintBoundaries: false,
          itemBuilder: (_, index) {
            final stock = StockSymbol.values[index];
            return QuoteRow(
              key: ValueKey(stock),
              symbol: stock,
              flashOnTick: true,
              onTap: () => context.push(ticketLocation(stock)),
            );
          },
          separatorBuilder: (_, _) => const Divider(),
        ),
      ),
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Day changes are measured from the simulated previous close.',
            style: TextStyle(color: TradingColors.muted, fontSize: 12),
          ),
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
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: TradingColors.green, size: 9),
                SizedBox(width: 7),
                Flexible(
                  child: Text(
                    'Simulated market',
                    style: TextStyle(color: TradingColors.muted),
                  ),
                ),
              ],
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
                            child: Text('${rate.label} · ${rate.perStock}/s'),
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
      ],
    );
  }
}
