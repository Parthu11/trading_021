import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/trading_theme.dart';
import '../../../core/money/money.dart';
import '../domain/quote.dart';
import '../domain/stock.dart';
import 'market_providers.dart';

class StockLabel extends StatelessWidget {
  const StockLabel(this.symbol, {super.key});

  final StockSymbol symbol;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(symbol.ticker, style: const TextStyle(fontWeight: FontWeight.w800)),
      Text(
        symbol.company,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: TradingColors.muted),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    ],
  );
}

class QuoteDetails extends StatelessWidget {
  const QuoteDetails({super.key, required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final color = TradingColors.movement(quote.changePaise);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(formatPaise(quote.pricePaise), style: numberStyle),
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Icon(
              switch (quote.changePaise) {
                > 0 => Icons.arrow_drop_up_rounded,
                < 0 => Icons.arrow_drop_down_rounded,
                _ => Icons.remove_rounded,
              },
              size: 16,
              color: color,
            ),
            Text(
              '${formatPaise(quote.changePaise, signed: true, currency: false)} '
              '(${formatPercent(quote.changeHundredths, signed: true)})',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodySmall
                  ?.merge(numberStyle)
                  .copyWith(color: color),
            ),
          ],
        ),
      ],
    );
  }
}

class QuoteRow extends ConsumerWidget {
  const QuoteRow({super.key, required this.symbol, this.onTap});

  final StockSymbol symbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RepaintBoundary(
    child: _FlashRow(
      quote: ref.watch(quoteProvider(symbol)),
      onTap: onTap,
      label: StockLabel(symbol),
    ),
  );
}

class _FlashRow extends StatefulWidget {
  const _FlashRow({
    required this.quote,
    required this.label,
    required this.onTap,
  });

  final Quote quote;
  final Widget label;
  final VoidCallback? onTap;

  @override
  State<_FlashRow> createState() => _FlashRowState();
}

class _FlashRowState extends State<_FlashRow>
    with SingleTickerProviderStateMixin {
  late final _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant _FlashRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quote.sequence != oldWidget.quote.sequence) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _flash.value = 1;
      } else {
        _flash.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final direction = widget.quote.tickDirection;
    return AnimatedBuilder(
      animation: _flash,
      child: InkWell(
        onTap: widget.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              children: [
                Expanded(child: widget.label),
                const SizedBox(width: 8),
                Expanded(child: QuoteDetails(quote: widget.quote)),
              ],
            ),
          ),
        ),
      ),
      builder: (_, child) => ColoredBox(
        key: ValueKey('flash-${widget.quote.symbol.ticker}'),
        color: Color.lerp(
          direction < 0 ? TradingColors.redWash : TradingColors.greenWash,
          Colors.white,
          _flash.value,
        )!,
        child: child,
      ),
    );
  }
}
