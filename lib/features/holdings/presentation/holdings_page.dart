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
    final selected = ref.watch(holdingsFilterProvider);
    final counts = ref.watch(holdingsFilterCountsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 5,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final filter in HoldingsFilter.values)
              ChoiceChip(
                label: Text(
                  '${filter.label} (${switch (filter) {
                    HoldingsFilter.all => counts.all,
                    HoldingsFilter.gainers => counts.gainers,
                    HoldingsFilter.losers => counts.losers,
                  }})',
                ),
                showCheckmark: false,
                selected: filter == selected,
                selectedColor: TradingColors.blueWash,
                labelStyle: TextStyle(
                  color: filter == selected
                      ? TradingColors.blue
                      : TradingColors.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 3),
                shape: const StadiumBorder(),
                side: const BorderSide(color: TradingColors.line),
                onSelected: (_) =>
                    ref.read(holdingsFilterProvider.notifier).select(filter),
              ),
            PopupMenuButton<HoldingsSort>(
              tooltip: 'Sort holdings',
              initialValue: sort,
              onSelected: ref.read(holdingsSortProvider.notifier).changeSort,
              itemBuilder: (_) => [
                for (final option in HoldingsSort.values)
                  PopupMenuItem(value: option, child: Text(option.label)),
              ],
              icon: const Icon(
                Icons.swap_vert_rounded,
                color: TradingColors.navy,
              ),
            ),
          ],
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
    if (symbols.isEmpty) {
      return const SliverToBoxAdapter(
        child: EmptyPanel(
          icon: Icons.filter_list_rounded,
          title: 'No matching holdings',
          message: 'Choose All to see every open position.',
        ),
      );
    }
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
      separatorBuilder: (_, _) => const Divider(),
    );
  }
}
