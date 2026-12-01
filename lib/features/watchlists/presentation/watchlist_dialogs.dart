import 'package:material_ui/material_ui.dart';

import '../../market/domain/stock.dart';
import '../../market/presentation/quote_row.dart';
import '../domain/watchlist.dart';

Future<String?> editWatchlistName(BuildContext context, {Watchlist? list}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(list: list),
    );

class _NameDialog extends StatefulWidget {
  const _NameDialog({this.list});
  final Watchlist? list;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _form = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.list?.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final creating = widget.list == null;
    return AlertDialog(
      scrollable: true,
      title: Text(creating ? 'Create watchlist' : 'Rename watchlist'),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(labelText: 'List name'),
          validator: (value) => watchlistNameError(value ?? ''),
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(creating ? 'Create' : 'Rename'),
        ),
      ],
    );
  }
}

Future<bool?> confirmWatchlistDelete(BuildContext context, Watchlist list) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Delete watchlist?'),
        content: Text('“${list.name}” and its saved stocks will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

Future<StockSymbol?> pickWatchlistStock(BuildContext context, Watchlist list) =>
    showModalBottomSheet<StockSymbol>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.78,
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Add stock',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close stock picker',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: StockSymbol.values.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final symbol = StockSymbol.values[index];
                    final added = list.symbols.contains(symbol);
                    return ListTile(
                      key: ValueKey('pick-${symbol.ticker}'),
                      enabled: !added,
                      title: StockLabel(symbol),
                      trailing: added
                          ? const Text('Added')
                          : const Icon(Icons.add_rounded),
                      onTap: added
                          ? null
                          : () => Navigator.pop(context, symbol),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
