import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../market/domain/stock.dart';
import '../domain/watchlist.dart';

final class SqliteWatchlists implements WatchlistRepository {
  const SqliteWatchlists(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Watchlist>> watchLists() {
    final lists = _db.watchlistRecords;
    final entries = _db.watchlistEntries;
    final query =
        _db.select(lists).join([
          leftOuterJoin(entries, entries.listId.equalsExp(lists.id)),
        ])..orderBy([
          OrderingTerm.asc(lists.id),
          OrderingTerm.asc(entries.position),
        ]);

    return query.watch().map((rows) {
      final groups = <ListRow, List<StockSymbol>>{};
      for (final row in rows) {
        final symbols = groups.putIfAbsent(row.readTable(lists), () => []);
        final entry = row.readTableOrNull(entries);
        if (entry != null) symbols.add(StockSymbol.stored(entry.symbol));
      }
      return List.unmodifiable([
        for (final group in groups.entries)
          Watchlist(group.key.id, group.key.name, group.value),
      ]);
    });
  }
}
