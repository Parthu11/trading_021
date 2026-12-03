import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/trading_theme.dart';
import '../../../core/money/money.dart';
import '../../market/domain/stock.dart';
import '../../trading/domain/trading.dart';
import '../domain/portfolio.dart';
import 'portfolio_providers.dart';

bool _usesColumns(BuildContext context, BoxConstraints constraints) =>
    constraints.maxWidth >= 292 &&
    MediaQuery.textScalerOf(context).scale(14) <= 19;

class HoldingColumnLabels extends StatelessWidget {
  const HoldingColumnLabels({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (!_usesColumns(context, constraints)) return const SizedBox.shrink();
      const labelStyle = TextStyle(
        color: TradingColors.ink,
        fontSize: 12,
        letterSpacing: 0,
      );
      return const DecoratedBox(
        decoration: BoxDecoration(
          color: TradingColors.neutralWash,
          borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text('Symbol\nQty · Avg. cost', style: labelStyle),
              ),
              SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: Text(
                  'LTP\nCurrent value',
                  style: labelStyle,
                  textAlign: TextAlign.end,
                ),
              ),
              SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: Text(
                  'P&L\n(%)',
                  style: labelStyle,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class HoldingRow extends ConsumerWidget {
  const HoldingRow({super.key, required this.symbol});
  final StockSymbol symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(holdingMetricsProvider(symbol));
    if (metrics == null) return const SizedBox.shrink();
    return RepaintBoundary(
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: () =>
              context.push(ticketLocation(symbol, side: TradeSide.sell)),
          child: LayoutBuilder(
            builder: (context, constraints) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: _usesColumns(context, constraints)
                  ? _Columns(metrics: metrics)
                  : _Stacked(metrics: metrics),
            ),
          ),
        ),
      ),
    );
  }
}

class _Columns extends StatelessWidget {
  const _Columns({required this.metrics});

  final HoldingMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final pnlColor = TradingColors.movement(metrics.pnlPaise);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: _Metric(
            primary: metrics.symbol.ticker,
            secondary:
                '${metrics.quantity} · ${formatPaise(metrics.averagePaise)}',
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 3,
          child: _Metric(
            primary: formatPaise(metrics.pricePaise),
            secondary: formatPaise(metrics.currentPaise),
            alignEnd: true,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 3,
          child: _Metric(
            primary: formatPaise(metrics.pnlPaise, signed: true),
            secondary:
                '(${formatPercent(metrics.pnlHundredths, signed: true)})',
            color: pnlColor,
            alignEnd: true,
          ),
        ),
      ],
    );
  }
}

class _Stacked extends StatelessWidget {
  const _Stacked({required this.metrics});

  final HoldingMetrics metrics;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(metrics.symbol.ticker, style: numberStyle),
      Text(
        '${metrics.quantity} shares · Avg. ${formatPaise(metrics.averagePaise)}',
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 14,
        runSpacing: 8,
        children: [
          _Metric(primary: formatPaise(metrics.pricePaise), secondary: 'LTP'),
          _Metric(
            primary: formatPaise(metrics.currentPaise),
            secondary: 'Current value',
          ),
          _Metric(
            primary: formatPaise(metrics.pnlPaise, signed: true),
            secondary:
                'P&L ${formatPercent(metrics.pnlHundredths, signed: true)}',
            color: TradingColors.movement(metrics.pnlPaise),
          ),
        ],
      ),
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.primary,
    required this.secondary,
    this.color,
    this.alignEnd = false,
  });

  final String primary;
  final String secondary;
  final Color? color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(
        primary,
        style: numberStyle.copyWith(
          color: color,
          fontSize: 14,
          letterSpacing: 0,
        ),
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
      ),
      Text(
        secondary,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color ?? TradingColors.muted,
          fontFeatures: numberStyle.fontFeatures,
        ),
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
      ),
    ],
  );
}
