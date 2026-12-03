import 'package:material_ui/material_ui.dart';

import 'theme/trading_theme.dart';

enum TradingTab {
  watchlists('Watchlists', '/watchlists', Icons.wallet_outlined, Icons.wallet),
  market(
    'Market',
    '/market',
    Icons.bar_chart_outlined,
    Icons.bar_chart_rounded,
  ),
  trade('Trade', '/trade', Icons.swap_horiz_rounded, Icons.swap_horiz_rounded),
  holdings('Holdings', '/holdings', Icons.work_outline, Icons.work_rounded);

  const TradingTab(this.label, this.path, this.icon, this.selectedIcon);

  final String label;
  final String path;
  final IconData icon;
  final IconData selectedIcon;
}

class TradingNavigation extends StatelessWidget {
  const TradingNavigation({super.key, required this.selected, this.onSelected});

  final TradingTab selected;
  final ValueChanged<TradingTab>? onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: TradingColors.line)),
    ),
    child: NavigationBar(
      selectedIndex: selected.index,
      onDestinationSelected: onSelected == null
          ? null
          : (index) => onSelected!(TradingTab.values[index]),
      destinations: [
        for (final tab in TradingTab.values)
          NavigationDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
            label: tab.label,
            enabled: onSelected != null,
          ),
      ],
    ),
  );
}
