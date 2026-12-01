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
}
