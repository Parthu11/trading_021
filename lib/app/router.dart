import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/screen_widgets.dart';
import '../features/holdings/presentation/holdings_page.dart';
import '../features/market/domain/stock.dart';
import '../features/market/presentation/market_page.dart';
import '../features/trading/domain/trading.dart';
import '../features/trading/presentation/order_pages.dart';
import '../features/trading/presentation/ticket_page.dart';
import '../features/trading/presentation/trade_picker_page.dart';
import '../features/watchlists/presentation/watchlists_page.dart';
import 'theme/trading_theme.dart';
import 'trading_navigation.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: TradingTab.watchlists.path,
    errorBuilder: (_, _) => const _MissingPage(),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _TradingShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: TradingTab.watchlists.path,
                builder: (_, _) => const WatchlistsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: TradingTab.market.path,
                builder: (_, _) => const MarketPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: TradingTab.trade.path,
                builder: (_, _) => const TradePickerPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: TradingTab.holdings.path,
                builder: (_, _) => const HoldingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/trade/:symbol',
        builder: (_, state) {
          final symbol = StockSymbol.parse(state.pathParameters['symbol']);
          if (symbol == null) return const _MissingPage();
          final side = state.uri.queryParameters['side'] == 'sell'
              ? TradeSide.sell
              : TradeSide.buy;
          return TicketPage(symbol: symbol, initialSide: side);
        },
      ),
      GoRoute(path: '/orders', builder: (_, _) => const OrderHistoryPage()),
      GoRoute(
        path: '/orders/:id',
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          return id == null || id < 1
              ? const _MissingPage()
              : OrderPage(id: id);
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _TradingShell extends StatelessWidget {
  const _TradingShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.equalizer_rounded, color: TradingColors.green, size: 24),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              '021 Trading App',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Order history',
          onPressed: () => context.push('/orders'),
          icon: const Icon(Icons.receipt_long_outlined),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(top: false, bottom: false, child: shell),
    bottomNavigationBar: TradingNavigation(
      selected: TradingTab.values[shell.currentIndex],
      onSelected: (tab) => shell.goBranch(tab.index),
    ),
  );
}

class _MissingPage extends StatelessWidget {
  const _MissingPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Page unavailable')),
    body: Center(
      child: EmptyPanel(
        icon: Icons.link_off_rounded,
        title: 'Page unavailable',
        message: 'This address does not match a screen.',
        action: FilledButton(
          onPressed: () => context.go('/watchlists'),
          child: const Text('Open watchlists'),
        ),
      ),
    ),
  );
}
