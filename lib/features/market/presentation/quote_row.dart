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
  const QuoteRow({
    super.key,
    required this.symbol,
    this.onTap,
    this.flashOnTick = false,
  });

  final StockSymbol symbol;
  final VoidCallback? onTap;
  final bool flashOnTick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final content = _QuoteContent(quote: quote, onTap: onTap);
    return RepaintBoundary(
      child: flashOnTick ? _TickFlash(quote: quote, child: content) : content,
    );
  }
}

class _QuoteContent extends StatelessWidget {
  const _QuoteContent({required this.quote, required this.onTap});
  final Quote quote;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            Expanded(child: StockLabel(quote.symbol)),
            const SizedBox(width: 8),
            Expanded(child: QuoteDetails(quote: quote)),
          ],
        ),
      ),
    ),
  );
}

class _TickFlash extends StatefulWidget {
  const _TickFlash({required this.quote, required this.child});

  final Quote quote;
  final Widget child;

  @override
  State<_TickFlash> createState() => _TickFlashState();
}

class _TickFlashState extends State<_TickFlash>
    with SingleTickerProviderStateMixin {
  bool _highlighted = false;

  late final AnimationController _flash;

  @override
  void initState() {
    super.initState();
    // Only the end of the highlight schedules a rebuild.
    _flash =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 130),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(() => _highlighted = false);
          }
        });
  }

  @override
  void didUpdateWidget(covariant _TickFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quote.sequence == oldWidget.quote.sequence) return;
    _highlighted = !MediaQuery.disableAnimationsOf(context);
    if (_highlighted) {
      _flash.forward(from: 0);
    } else {
      _flash.stop();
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
    final ticker = widget.quote.symbol.ticker;
    return ColoredBox(
      key: ValueKey('flash-$ticker'),
      color: _highlighted
          ? (direction < 0 ? TradingColors.redWash : TradingColors.greenWash)
          : Colors.white,
      child: Stack(
        children: [
          widget.child,
          if (_highlighted && direction != 0)
            PositionedDirectional(
              start: 1,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: Icon(
                  direction > 0
                      ? Icons.arrow_drop_up_rounded
                      : Icons.arrow_drop_down_rounded,
                  key: ValueKey('tick-direction-$ticker'),
                  size: 12,
                  color: TradingColors.movement(direction),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
