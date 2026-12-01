import 'package:flutter/material.dart';

import '../../../core/money/money.dart';
import '../../../core/widgets/screen_widgets.dart';
import '../domain/stock.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const ScreenTitle('Live Market'),
      const Text('Simulated market'),
      for (final stock in StockSymbol.values)
        ListTile(
          title: Text(stock.ticker),
          subtitle: Text(stock.company),
          trailing: Text(formatPaise(stock.openPaise)),
        ),
    ],
  );
}
