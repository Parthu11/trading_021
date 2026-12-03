import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/widgets/screen_widgets.dart';
import '../../market/domain/stock.dart';
import '../../market/presentation/quote_row.dart';

class TradePickerPage extends StatelessWidget {
  const TradePickerPage({super.key});

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: const PageStorageKey('trade-picker-scroll'),
    slivers: [
      const SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
        sliver: SliverToBoxAdapter(child: ScreenTitle('Choose a stock')),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        sliver: SliverList.separated(
          itemCount: StockSymbol.values.length,
          addRepaintBoundaries: false,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (_, index) {
            final symbol = StockSymbol.values[index];
            return Material(
              color: Colors.white,
              child: QuoteRow(
                key: ValueKey(symbol),
                symbol: symbol,
                marketColumns: true,
                onTap: () => context.push(ticketLocation(symbol)),
              ),
            );
          },
        ),
      ),
    ],
  );
}
