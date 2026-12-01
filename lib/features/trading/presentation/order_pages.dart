import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/trading_theme.dart';
import '../../../core/money/money.dart';
import '../../../core/widgets/screen_widgets.dart';
import '../domain/trading.dart';
import 'trading_providers.dart';

class OrderHistoryPage extends ConsumerWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Order history')),
    body: SafeArea(
      child: ref
          .watch(ordersProvider)
          .when(
            data: (orders) {
              if (orders.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: EmptyPanel(
                    icon: Icons.receipt_long_outlined,
                    title: 'No orders yet',
                    message: 'Your filled simulated orders will appear here.',
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final side = order.side.label;
                  return Surface(
                    child: InkWell(
                      key: ValueKey('order-${order.id}'),
                      onTap: () => context.push(orderLocation(order.id)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$side ${order.symbol.ticker}',
                                    style: numberStyle,
                                  ),
                                  Text(
                                    '${order.quantity} shares · ${_date(order.filledAt)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: Text(
                                formatPaise(order.valuePaise),
                                textAlign: TextAlign.end,
                                style: numberStyle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
            error: (_, _) => Center(
              child: RetryPanel(
                message: 'Order history could not be loaded.',
                onRetry: () => ref.invalidate(ordersProvider),
              ),
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Loading order history',
              ),
            ),
          ),
    ),
  );
}

class OrderPage extends ConsumerWidget {
  const OrderPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Order details')),
    body: SafeArea(
      child: ref
          .watch(orderProvider(id))
          .when(
            data: (order) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (order == null)
                  const EmptyPanel(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order unavailable',
                    message: 'This order could not be found in local history.',
                  )
                else
                  _FillReceipt(order: order),
              ],
            ),
            error: (_, _) => Center(
              child: RetryPanel(
                message: 'This order could not be loaded.',
                onRetry: () => ref.invalidate(orderProvider(id)),
              ),
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(semanticsLabel: 'Loading order'),
            ),
          ),
    ),
  );
}

class _FillReceipt extends StatelessWidget {
  const _FillReceipt({required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Surface(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: TradingColors.green,
                size: 40,
              ),
              const SizedBox(height: 10),
              const ScreenTitle('Order filled'),
              const SizedBox(height: 6),
              Text(
                '${order.side.label} ${order.symbol.ticker}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Simulated market order #${order.id}',
                style: const TextStyle(color: TradingColors.muted),
              ),
              const SizedBox(height: 18),
              const Divider(),
              _ReceiptLine(
                label: 'Filled quantity',
                value: '${order.quantity}',
              ),
              _ReceiptLine(
                label: 'Execution price',
                value: formatPaise(order.pricePaise),
              ),
              _ReceiptLine(
                label: 'Order value',
                value: formatPaise(order.valuePaise),
              ),
              _ReceiptLine(
                label: 'Wallet after fill',
                value: formatPaise(order.balancePaise),
              ),
              _ReceiptLine(label: 'Filled at', value: _date(order.filledAt)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: () => context.go('/holdings'),
        child: const Text('View holdings'),
      ),
      if (context.canPop())
        TextButton(onPressed: () => context.pop(), child: const Text('Back')),
    ],
  );
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(value, textAlign: TextAlign.end, style: numberStyle),
        ),
      ],
    ),
  );
}

String _date(DateTime timestamp) =>
    DateFormat('d MMM yyyy, HH:mm:ss', 'en_US').format(timestamp.toLocal());
