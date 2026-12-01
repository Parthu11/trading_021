import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/screen_widgets.dart';
import '../../market/domain/stock.dart';
import '../domain/trading.dart';

class TicketPage extends StatelessWidget {
  const TicketPage({
    super.key,
    required this.symbol,
    required this.initialSide,
  });

  final StockSymbol symbol;
  final TradeSide initialSide;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        '${initialSide.label} / ${initialSide == TradeSide.buy ? 'Sell' : 'Buy'}',
      ),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [ScreenTitle(symbol.ticker), Text(symbol.company)],
      ),
    ),
  );
}
