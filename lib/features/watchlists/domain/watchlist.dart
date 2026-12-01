import '../../market/domain/stock.dart';

final class Watchlist {
  Watchlist(this.id, this.name, Iterable<StockSymbol> symbols)
    : symbols = List.unmodifiable(symbols);

  final int id;
  final String name;
  final List<StockSymbol> symbols;
}

abstract interface class WatchlistRepository {
  Stream<List<Watchlist>> watchLists();
  Future<int> create(String name);
  Future<void> rename(int listId, String name);
  Future<void> delete(int listId);
  Future<void> add(int listId, StockSymbol symbol);
  Future<void> remove(int listId, StockSymbol symbol);
  Future<void> reorder(int listId, List<StockSymbol> symbols);
}

const watchlistNameLimit = 30;

final class WatchlistFailure implements Exception {
  const WatchlistFailure(this.message);
  final String message;
}

String? watchlistNameError(String value) {
  final name = value.trim();
  if (name.isEmpty) return 'Enter a list name.';
  if (name.length > watchlistNameLimit) {
    return 'Use $watchlistNameLimit characters or fewer.';
  }
  return null;
}
