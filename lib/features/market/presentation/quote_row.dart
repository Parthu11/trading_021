import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/trading_theme.dart';
import '../../../core/money/money.dart';
import '../domain/quote.dart';
import '../domain/stock.dart';
import 'market_providers.dart';

class StockLabel extends StatelessWidget {
  const StockLabel(this.symbol, {super.key, this.compact = false});

  final StockSymbol symbol;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(symbol.ticker, style: const TextStyle(fontWeight: FontWeight.w800)),
      Text(
        symbol.company,
        style: TextStyle(
          color: TradingColors.muted,
          fontSize: compact ? 11 : 12,
          letterSpacing: 0,
        ),
        maxLines: compact ? 1 : 2,
        overflow: TextOverflow.ellipsis,
      ),
    ],
  );
}

class QuoteDetails extends StatelessWidget {
  const QuoteDetails({
    super.key,
    required this.quote,
    this.flashOnTick = false,
  });

  final Quote quote;
  final bool flashOnTick;

  @override
  Widget build(BuildContext context) {
    final color = TradingColors.movement(quote.changePaise);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        _LastPrice(quote: quote, flashOnTick: flashOnTick),
        Text(
          '${formatPaise(quote.changePaise, signed: true, currency: false)} '
          '(${formatPercent(quote.changeHundredths, signed: true)})',
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.bodySmall
              ?.merge(numberStyle)
              .copyWith(color: color, letterSpacing: 0),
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
    this.marketColumns = false,
    this.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
  });

  final StockSymbol symbol;
  final VoidCallback? onTap;
  final bool flashOnTick;
  final bool marketColumns;
  final Widget? leading;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final content = InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: marketColumns
            ? _MarketQuote(quote: quote, flashOnTick: flashOnTick)
            : Padding(
                padding: padding,
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: 10),
                    ],
                    Expanded(child: StockLabel(quote.symbol)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: QuoteDetails(
                        quote: quote,
                        flashOnTick: flashOnTick,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
    return RepaintBoundary(child: content);
  }
}

bool _usesMarketColumns(BuildContext context, BoxConstraints constraints) =>
    constraints.maxWidth >= 318 &&
    MediaQuery.textScalerOf(context).scale(14) <= 16;

class MarketColumnLabels extends StatelessWidget {
  const MarketColumnLabels({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final usesColumns = _usesMarketColumns(context, constraints);
      const style = TextStyle(
        color: TradingColors.muted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      );
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
        child: Row(
          children: [
            const Expanded(flex: 10, child: Text('Stock', style: style)),
            if (usesColumns)
              const Expanded(
                flex: 9,
                child: Text(
                  'Last price',
                  textAlign: TextAlign.end,
                  style: style,
                ),
              ),
            Expanded(
              flex: 11,
              child: Text(
                usesColumns ? 'Day change' : 'Price · Day change',
                textAlign: TextAlign.end,
                style: style,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _MarketQuote extends StatelessWidget {
  const _MarketQuote({required this.quote, required this.flashOnTick});

  final Quote quote;
  final bool flashOnTick;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (!_usesMarketColumns(context, constraints)) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          child: Row(
            children: [
              Expanded(child: StockLabel(quote.symbol)),
              const SizedBox(width: 8),
              Expanded(
                child: QuoteDetails(quote: quote, flashOnTick: flashOnTick),
              ),
            ],
          ),
        );
      }

      final color = TradingColors.movement(quote.changePaise);
      final wash = switch (quote.changePaise) {
        > 0 => TradingColors.greenWash,
        < 0 => TradingColors.redWash,
        _ => TradingColors.neutralWash,
      };
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 5, 6),
        child: Row(
          children: [
            Expanded(flex: 10, child: StockLabel(quote.symbol, compact: true)),
            const SizedBox(width: 4),
            Expanded(
              flex: 9,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _LastPrice(quote: quote, flashOnTick: flashOnTick),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              flex: 5,
              child: Text(
                formatPaise(quote.changePaise, signed: true, currency: false),
                textAlign: TextAlign.end,
                style: numberStyle.copyWith(
                  color: color,
                  fontSize: 12,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: wash,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 3,
                  ),
                  child: Text(
                    formatPercent(quote.changeHundredths, signed: true),
                    textAlign: TextAlign.center,
                    style: numberStyle.copyWith(
                      color: color,
                      fontSize: 12,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _LastPrice extends StatelessWidget {
  const _LastPrice({required this.quote, required this.flashOnTick});

  final Quote quote;
  final bool flashOnTick;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      formatPaise(quote.pricePaise),
      style: numberStyle.copyWith(fontSize: 14, letterSpacing: 0),
      textAlign: TextAlign.end,
    );
    return flashOnTick ? _TickFlash(quote: quote, child: label) : label;
  }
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
          duration: const Duration(milliseconds: 180),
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
    _highlighted =
        widget.quote.tickDirection != 0 &&
        !MediaQuery.disableAnimationsOf(context);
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
    final highlighted =
        _highlighted && !MediaQuery.disableAnimationsOf(context);
    return DecoratedBox(
      key: ValueKey('flash-$ticker'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: highlighted
            ? (direction < 0 ? TradingColors.redWash : TradingColors.greenWash)
            : Colors.transparent,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(0, 2, 2, 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (highlighted)
              Icon(
                direction > 0
                    ? Icons.arrow_drop_up_rounded
                    : Icons.arrow_drop_down_rounded,
                key: ValueKey('tick-direction-$ticker'),
                semanticLabel: direction > 0
                    ? 'Price tick up'
                    : 'Price tick down',
                size: 14,
                color: TradingColors.movement(direction),
              )
            else
              const SizedBox(width: 14),
            Flexible(child: widget.child),
          ],
        ),
      ),
    );
  }
}
