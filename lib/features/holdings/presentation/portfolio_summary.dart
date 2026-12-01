import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/trading_theme.dart';
import '../../../core/money/money.dart';
import 'portfolio_providers.dart';

class PortfolioSummary extends ConsumerWidget {
  const PortfolioSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(portfolioTotalsProvider);
    if (totals == null) return const SizedBox.shrink();
    final pnlColor = switch (totals.pnlPaise) {
      > 0 => const Color(0xFF8BF2B8),
      < 0 => const Color(0xFFFFBAC3),
      _ => Colors.white,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3158A6), Color(0xFF102C63)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _TotalValue(
                    label: 'Total invested',
                    value: formatPaise(totals.investedPaise),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TotalValue(
                    label: 'Current value',
                    value: formatPaise(totals.currentPaise),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text('Total P&L', style: TextStyle(color: Color(0xFFDDE8FF))),
            Wrap(
              spacing: 8,
              children: [
                Text(
                  formatPaise(totals.pnlPaise, signed: true),
                  key: const ValueKey('portfolio-pnl'),
                  style: numberStyle.copyWith(color: pnlColor, fontSize: 19),
                ),
                Text(
                  '(${formatPercent(totals.pnlHundredths, signed: true)})',
                  style: numberStyle.copyWith(color: pnlColor, fontSize: 19),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalValue extends StatelessWidget {
  const _TotalValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: Color(0xFFDDE8FF))),
      const SizedBox(height: 3),
      Text(
        value,
        style: numberStyle.copyWith(color: Colors.white, fontSize: 16),
      ),
    ],
  );
}
