import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/money/money.dart';
import '../../../core/widgets/screen_widgets.dart';
import '../../../app/routes.dart';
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
            data: (orders) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (orders.isEmpty)
                  const EmptyPanel(
                    icon: Icons.receipt_long_outlined,
                    title: 'No orders yet',
                    message: 'Your filled simulated orders will appear here.',
                  ),
                for (final order in orders)
                  ListTile(
                    title: Text('${order.side.label} ${order.symbol.ticker}'),
                    subtitle: Text('${order.quantity} shares'),
                    trailing: Text(formatPaise(order.valuePaise)),
                    onTap: () => context.push(orderLocation(order.id)),
                  ),
              ],
            ),
            error: (_, _) => Center(
              child: RetryPanel(
                message: 'Order history could not be loaded.',
                onRetry: () => ref.invalidate(ordersProvider),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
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
                else ...[
                  ScreenTitle('${order.side.label} ${order.symbol.ticker}'),
                  ListTile(
                    title: const Text('Filled quantity'),
                    trailing: Text('${order.quantity}'),
                  ),
                  ListTile(
                    title: const Text('Execution price'),
                    trailing: Text(formatPaise(order.pricePaise)),
                  ),
                  ListTile(
                    title: const Text('Order value'),
                    trailing: Text(formatPaise(order.valuePaise)),
                  ),
                  ListTile(
                    title: const Text('Wallet after fill'),
                    trailing: Text(formatPaise(order.balancePaise)),
                  ),
                ],
              ],
            ),
            error: (_, _) => Center(
              child: RetryPanel(
                message: 'This order could not be loaded.',
                onRetry: () => ref.invalidate(orderProvider(id)),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
    ),
  );
}
