import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/trading_theme.dart';
import '../../../core/widgets/screen_widgets.dart';
import '../../market/domain/stock.dart';
import '../../trading/presentation/trading_providers.dart';
import '../domain/portfolio.dart';
import 'holding_row.dart';
import 'portfolio_providers.dart';
import 'portfolio_summary.dart';

class HoldingsPage extends ConsumerWidget {
  const HoldingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasHoldings = ref.watch(
      portfolioProvider.select(
        (account) => account.whenData((portfolio) => portfolio.rows.isNotEmpty),
      ),
    );
    return hasHoldings.when(
      data: (hasPositions) => CustomScrollView(
        key: const PageStorageKey('holdings-scroll'),
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScreenTitle('Holdings'),
                  SizedBox(height: 12),
                  PortfolioSummary(),
                ],
              ),
            ),
          ),
          if (hasPositions) ...[
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(child: _HoldingsHeader()),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: _HoldingsRows(),
            ),
          ] else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: EmptyPanel(
                  icon: Icons.work_outline_rounded,
                  title: 'No holdings yet',
                  message: 'Your open stock positions will appear here.',
                  action: FilledButton(
                    onPressed: () => context.go('/market'),
                    child: const Text('Explore market'),
                  ),
                ),
              ),
            ),
        ],
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading holdings'),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.all(16),
        child: RetryPanel(
          message: 'Holdings could not be loaded.',
          onRetry: () => ref.invalidate(accountProvider),
        ),
      ),
    );
  }
}

class _HoldingsHeader extends ConsumerWidget {
  const _HoldingsHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sort = ref.watch(holdingsSortProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: PopupMenuButton<HoldingsSort>(
            tooltip: 'Sort holdings',
            initialValue: sort,
            onSelected: ref.read(holdingsSortProvider.notifier).changeSort,
            itemBuilder: (_) => [
              for (final option in HoldingsSort.values)
                PopupMenuItem(value: option, child: Text(option.label)),
            ],
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.swap_vert_rounded,
                    size: 20,
                    color: TradingColors.navy,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Sort by ${sort.label}',
                      style: const TextStyle(color: TradingColors.navy),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.expand_more_rounded,
                    size: 18,
                    color: TradingColors.navy,
                  ),
                ],
              ),
            ),
          ),
        ),
        const HoldingColumnLabels(),
      ],
    );
  }
}

class _HoldingsRows extends ConsumerWidget {
  const _HoldingsRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbols = ref.watch(holdingOrderProvider).symbols;
    return SliverList.separated(
      itemCount: symbols.length,
      addRepaintBoundaries: false,
      findItemIndexCallback: (key) {
        if (key is! ValueKey<StockSymbol>) return null;
        final index = symbols.indexOf(key.value);
        return index < 0 ? null : index;
      },
      itemBuilder: (_, index) =>
          HoldingRow(key: ValueKey(symbols[index]), symbol: symbols[index]),
      separatorBuilder: (_, _) => const SizedBox(height: 3),
    );
  }
}
