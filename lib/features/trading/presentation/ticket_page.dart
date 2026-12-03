import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/trading_theme.dart';
import '../../../app/trading_navigation.dart';
import '../../../core/money/money.dart';
import '../../../core/widgets/screen_widgets.dart';
import '../../market/domain/stock.dart';
import '../../market/presentation/market_providers.dart';
import '../../market/presentation/quote_row.dart';
import '../domain/trading.dart';
import 'ticket_controller.dart';
import 'trading_providers.dart';

class TicketPage extends ConsumerStatefulWidget {
  const TicketPage({
    super.key,
    required this.symbol,
    required this.initialSide,
  });

  final StockSymbol symbol;
  final TradeSide initialSide;

  @override
  ConsumerState<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends ConsumerState<TicketPage> {
  final _quantity = TextEditingController(text: '1');

  TicketArgs get _ticket =>
      (symbol: widget.symbol, initialSide: widget.initialSide);

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  void _step(int amount) {
    final next = ((parseQuantity(_quantity.text) ?? 0) + amount).clamp(
      1,
      maxQuantity,
    );
    final text = '$next';
    _quantity.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    ref.read(ticketProvider(_ticket).notifier).setQuantity(text);
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final fill = await ref.read(ticketProvider(_ticket).notifier).submit();
    if (fill != null && mounted) {
      context.pushReplacement(orderLocation(fill.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ticketProvider(_ticket));
    final controller = ref.read(ticketProvider(_ticket).notifier);
    final blocked = state.saving || state.filled;
    final color = state.side == TradeSide.buy
        ? TradingColors.green
        : TradingColors.red;

    return PopScope(
      canPop: !state.saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Buy / Sell')),
        bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : TradingNavigation(
                selected: TradingTab.trade,
                onSelected: blocked ? null : (tab) => context.go(tab.path),
              ),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  key: const ValueKey('ticket-scroll'),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Surface(
                        child: QuoteRow(
                          symbol: widget.symbol,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 16,
                          ),
                          leading: CircleAvatar(
                            radius: 20,
                            backgroundColor: const Color(0xFFF6ECD7),
                            foregroundColor: const Color(0xFF735022),
                            child: Text(
                              widget.symbol.ticker[0],
                              style: numberStyle,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SideSelector(
                        selected: state.side,
                        onChanged: blocked ? null : controller.selectSide,
                      ),
                      const SizedBox(height: 22),
                      _Availability(symbol: widget.symbol, side: state.side),
                      const SizedBox(height: 16),
                      const _FieldTitle('Order type'),
                      const Surface(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Text('Market'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _FieldTitle('Quantity'),
                      _QuantityField(
                        controller: _quantity,
                        enabled: !blocked,
                        onStep: _step,
                        onChanged: controller.setQuantity,
                      ),
                      const SizedBox(height: 16),
                      const _FieldTitle('Estimated order value'),
                      _ProjectedValue(
                        symbol: widget.symbol,
                        quantity: parseQuantity(state.quantity),
                        side: state.side,
                      ),
                      const SizedBox(height: 14),
                      const _MarketOrderNote(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.error case final error?) ...[
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: const TextStyle(
                            color: TradingColors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    FilledButton(
                      key: const ValueKey('submit-order'),
                      onPressed: blocked ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: color,
                        textStyle: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      child: state.saving
                          ? const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text('Placing order…'),
                              ],
                            )
                          : Text('Place ${state.side.label} Order'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideSelector extends StatelessWidget {
  const _SideSelector({required this.selected, required this.onChanged});

  final TradeSide selected;
  final ValueChanged<TradeSide>? onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (index, side) in TradeSide.values.indexed) ...[
        if (index > 0) const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            selected: side == selected,
            child: FilledButton(
              onPressed: onChanged == null ? null : () => onChanged!(side),
              style: FilledButton.styleFrom(
                backgroundColor: side != selected
                    ? TradingColors.neutralWash
                    : side == TradeSide.buy
                    ? TradingColors.green
                    : TradingColors.red,
                foregroundColor: side == selected
                    ? Colors.white
                    : TradingColors.ink,
                textStyle: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              child: Text(side.label),
            ),
          ),
        ),
      ],
    ],
  );
}

class _FieldTitle extends StatelessWidget {
  const _FieldTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}

class _QuantityField extends StatelessWidget {
  const _QuantityField({
    required this.controller,
    required this.enabled,
    required this.onStep,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<int> onStep;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Surface(
    child: Row(
      children: [
        IconButton(
          tooltip: 'Decrease quantity',
          style: IconButton.styleFrom(
            backgroundColor: TradingColors.neutralWash,
          ),
          onPressed: enabled ? () => onStep(-1) : null,
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: Semantics(
            label: 'Quantity',
            child: TextField(
              key: const ValueKey('order-quantity'),
              controller: controller,
              enabled: enabled,
              onChanged: onChanged,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.center,
              style: numberStyle,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Increase quantity',
          style: IconButton.styleFrom(
            backgroundColor: TradingColors.neutralWash,
          ),
          onPressed: enabled ? () => onStep(1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    ),
  );
}

class _Availability extends ConsumerWidget {
  const _Availability({required this.symbol, required this.side});

  final StockSymbol symbol;
  final TradeSide side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availability = ref.watch(
      accountProvider.select(
        (account) => account.whenData(
          (value) => side == TradeSide.buy
              ? value.balancePaise
              : value.holdings[symbol]?.quantity ?? 0,
        ),
      ),
    );
    return availability.when(
      data: (available) => DecoratedBox(
        decoration: BoxDecoration(
          color: TradingColors.blueWash,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                side == TradeSide.buy
                    ? Icons.account_balance_wallet_outlined
                    : Icons.work_outline_rounded,
                size: 20,
                color: TradingColors.navy,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  side == TradeSide.buy
                      ? 'Wallet balance'
                      : 'Available to sell',
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  side == TradeSide.buy
                      ? formatPaise(available)
                      : '$available shares',
                  style: numberStyle,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      ),
      loading: () => const LinearProgressIndicator(
        semanticsLabel: 'Loading trading account',
      ),
      error: (_, _) => RetryPanel(
        message: 'Trading account could not be loaded.',
        onRetry: () => ref.invalidate(accountProvider),
      ),
    );
  }
}

class _ProjectedValue extends ConsumerWidget {
  const _ProjectedValue({
    required this.symbol,
    required this.quantity,
    required this.side,
  });

  final StockSymbol symbol;
  final int? quantity;
  final TradeSide side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final price = ref.watch(
      quoteProvider(symbol).select((quote) => quote.pricePaise),
    );
    final quantity = this.quantity;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: side == TradeSide.buy
            ? TradingColors.greenWash
            : TradingColors.redWash,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          quantity == null ? '—' : formatPaise(quantity * price),
          key: const ValueKey('order-projection'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge
              ?.merge(numberStyle)
              .copyWith(
                color: side == TradeSide.buy
                    ? TradingColors.green
                    : TradingColors.red,
              ),
        ),
      ),
    );
  }
}

class _MarketOrderNote extends StatelessWidget {
  const _MarketOrderNote();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: TradingColors.blueWash,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: TradingColors.navy),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Orders fill at the simulated price when you submit.',
              style: TextStyle(color: TradingColors.ink, fontSize: 13),
            ),
          ),
        ],
      ),
    ),
  );
}
