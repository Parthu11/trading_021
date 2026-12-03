import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/trading_theme.dart';
import '../../../core/widgets/screen_widgets.dart';
import '../../market/domain/stock.dart';
import '../../market/presentation/quote_row.dart';
import '../domain/watchlist.dart';
import 'watchlist_dialogs.dart';
import 'watchlist_providers.dart';

enum _ListAction { create, rename, delete }

class WatchlistsPage extends ConsumerWidget {
  const WatchlistsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(watchlistsProvider)
      .when(
        data: (lists) => _WatchlistsContent(lists: lists),
        error: (_, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: RetryPanel(
            message: 'Watchlists could not be loaded.',
            onRetry: () => ref.invalidate(watchlistsProvider),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      );
}

class _WatchlistsContent extends ConsumerWidget {
  const _WatchlistsContent({required this.lists});
  final List<Watchlist> lists;

  Future<void> _manage(
    BuildContext context,
    WatchlistController controller,
    _ListAction action,
    Watchlist? list,
  ) async {
    switch (action) {
      case _ListAction.create:
      case _ListAction.rename:
        final name = await editWatchlistName(
          context,
          list: action == _ListAction.rename ? list : null,
        );
        if (name == null || !context.mounted) return;
        if (action == _ListAction.create) {
          await controller.create(name);
        } else {
          await controller.rename(list!.id, name);
        }
      case _ListAction.delete:
        final confirmed = await confirmWatchlistDelete(context, list!);
        if (confirmed == true && context.mounted) {
          await controller.delete(list.id);
        }
    }
  }

  Future<void> _pick(
    BuildContext context,
    WatchlistController controller,
    Watchlist list,
  ) async {
    final stock = await pickWatchlistStock(context, list);
    if (stock != null && context.mounted) await controller.add(list.id, stock);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(watchlistViewProvider);
    final controller = ref.read(watchlistViewProvider.notifier);
    final selected =
        lists.where((list) => list.id == state.selectedId).firstOrNull ??
        lists.firstOrNull;
    final symbols = selected?.symbols ?? const <StockSymbol>[];
    return Scaffold(
      floatingActionButton: symbols.isEmpty
          ? null
          : FloatingActionButton(
              tooltip: 'Add stock',
              onPressed: state.saving
                  ? null
                  : () => _pick(context, controller, selected!),
              foregroundColor: Colors.white,
              backgroundColor: TradingColors.navy,
              shape: const CircleBorder(),
              elevation: 3,
              child: const Icon(Icons.add_rounded, size: 28),
            ),
      body: CustomScrollView(
        key: const PageStorageKey('watchlist-scroll'),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: ScreenTitle('Watchlists')),
                      PopupMenuButton<_ListAction>(
                        tooltip: 'Manage watchlists',
                        enabled: !state.saving,
                        icon: const Icon(Icons.more_horiz_rounded),
                        onSelected: (action) =>
                            _manage(context, controller, action, selected),
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: _ListAction.create,
                            child: Text('Create watchlist'),
                          ),
                          if (selected != null) ...[
                            const PopupMenuItem(
                              value: _ListAction.rename,
                              child: Text('Rename watchlist'),
                            ),
                            const PopupMenuItem(
                              value: _ListAction.delete,
                              child: Text('Delete watchlist'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  if (lists.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final list in lists)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: ValueKey('watchlist-${list.id}'),
                                showCheckmark: false,
                                label: Text(list.name),
                                selected: list.id == selected?.id,
                                selectedColor: TradingColors.navy,
                                backgroundColor: TradingColors.neutralWash,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide.none,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 9,
                                ),
                                labelStyle: TextStyle(
                                  color: list.id == selected?.id
                                      ? Colors.white
                                      : TradingColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) => controller.select(list.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (state.error case final error?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: const TextStyle(color: TradingColors.red),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (symbols.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: EmptyPanel(
                  icon: Icons.playlist_add_rounded,
                  title: selected == null
                      ? 'No watchlists'
                      : 'No stocks in this list',
                  message: selected == null
                      ? 'Create a list to keep your stocks together.'
                      : 'Add stocks to follow their simulated prices.',
                  action: FilledButton.icon(
                    onPressed: state.saving
                        ? null
                        : () => selected == null
                              ? _manage(
                                  context,
                                  controller,
                                  _ListAction.create,
                                  null,
                                )
                              : _pick(context, controller, selected),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(
                      selected == null ? 'Create watchlist' : 'Add stock',
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 78),
              sliver: SliverReorderableList(
                key: ValueKey(selected!.id),
                itemCount: symbols.length,
                onReorderItem: (oldIndex, newIndex) {
                  final order = symbols.toList();
                  order.insert(newIndex, order.removeAt(oldIndex));
                  controller.reorder(selected.id, order);
                },
                itemBuilder: (_, index) {
                  final stock = symbols[index];
                  return _WatchlistRow(
                    key: ValueKey(stock),
                    index: index,
                    stock: stock,
                    isLast: index == symbols.length - 1,
                    saving: state.saving,
                    onRemove: () => controller.remove(selected.id, stock),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _WatchlistRow extends StatelessWidget {
  const _WatchlistRow({
    required super.key,
    required this.index,
    required this.stock,
    required this.isLast,
    required this.saving,
    required this.onRemove,
  });

  final int index;
  final StockSymbol stock;
  final bool isLast;
  final bool saving;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.vertical(
      top: index == 0 ? const Radius.circular(16) : Radius.zero,
      bottom: isLast ? const Radius.circular(16) : Radius.zero,
    ),
    child: Column(
      children: [
        Row(
          children: [
            ReorderableDragStartListener(
              key: ValueKey('drag-${stock.ticker}'),
              index: index,
              enabled: !saving,
              child: Tooltip(
                message: 'Drag to reorder ${stock.ticker}',
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.drag_indicator,
                    color: TradingColors.muted,
                    size: 21,
                  ),
                ),
              ),
            ),
            Expanded(
              child: QuoteRow(
                symbol: stock,
                padding: const EdgeInsets.symmetric(
                  vertical: 13,
                  horizontal: 1,
                ),
                onTap: () => context.push(ticketLocation(stock)),
              ),
            ),
            IconButton(
              tooltip: 'Remove ${stock.ticker}',
              onPressed: saving ? null : onRemove,
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
            ),
          ],
        ),
        if (!isLast) const Divider(indent: 10, endIndent: 10),
      ],
    ),
  );
}
