import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../market/domain/stock.dart';
import '../data/sqlite_watchlists.dart';
import '../domain/watchlist.dart';

final watchlistRepositoryProvider = Provider<WatchlistRepository>(
  (ref) => SqliteWatchlists(ref.watch(databaseProvider)),
);

final watchlistsProvider = StreamProvider<List<Watchlist>>(
  (ref) => ref.watch(watchlistRepositoryProvider).watchLists(),
  retry: (_, _) => null,
);

typedef WatchlistViewState = ({int? selectedId, bool saving, String? error});

final watchlistViewProvider =
    NotifierProvider<WatchlistController, WatchlistViewState>(
      WatchlistController.new,
    );

class WatchlistController extends Notifier<WatchlistViewState> {
  @override
  WatchlistViewState build() => (selectedId: null, saving: false, error: null);

  void select(int id) {
    state = (selectedId: id, saving: state.saving, error: null);
  }

  Future<void> create(String name) => _save((repository) async {
    final id = await repository.create(name);
    if (ref.mounted) select(id);
  });

  Future<void> rename(int id, String name) =>
      _save((repository) => repository.rename(id, name));

  Future<void> delete(int id) => _save((repository) => repository.delete(id));

  Future<void> add(int id, StockSymbol symbol) =>
      _save((repository) => repository.add(id, symbol));

  Future<void> remove(int id, StockSymbol symbol) =>
      _save((repository) => repository.remove(id, symbol));

  Future<void> reorder(int id, List<StockSymbol> symbols) =>
      _save((repository) => repository.reorder(id, symbols));

  Future<void> _save(Future<void> Function(WatchlistRepository) write) async {
    if (state.saving) return;
    state = (selectedId: state.selectedId, saving: true, error: null);
    try {
      await write(ref.read(watchlistRepositoryProvider));
      if (!ref.mounted) return;
      state = (selectedId: state.selectedId, saving: false, error: null);
    } on WatchlistFailure catch (failure) {
      if (!ref.mounted) return;
      state = (
        selectedId: state.selectedId,
        saving: false,
        error: failure.message,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = (
        selectedId: state.selectedId,
        saving: false,
        error: 'Could not save the watchlist. Try again.',
      );
    }
  }
}
