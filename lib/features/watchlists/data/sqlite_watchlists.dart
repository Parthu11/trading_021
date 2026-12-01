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

  @override
  Future<int> create(String name) {
    return _db
        .into(_db.watchlistRecords)
        .insert(WatchlistRecordsCompanion.insert(name: _validatedName(name)));
  }

  @override
  Future<void> rename(int listId, String name) async {
    final rows =
        await (_db.update(
          _db.watchlistRecords,
        )..where((row) => row.id.equals(listId))).write(
          WatchlistRecordsCompanion(name: Value(_validatedName(name))),
        );
    if (rows == 0) throw const WatchlistFailure('This watchlist was deleted.');
  }

  @override
  Future<void> delete(int listId) async {
    await (_db.delete(
      _db.watchlistRecords,
    )..where((row) => row.id.equals(listId))).go();
  }

  @override
  Future<void> add(int listId, StockSymbol symbol) => _db.transaction(() async {
    final list = await (_db.select(
      _db.watchlistRecords,
    )..where((row) => row.id.equals(listId))).getSingleOrNull();
    if (list == null) {
      throw const WatchlistFailure('This watchlist was deleted.');
    }
    final entries = await _entries(listId).get();
    if (entries.any((entry) => entry.symbol == symbol.ticker)) {
      throw const WatchlistFailure('This stock is already in the watchlist.');
    }
    await _db
        .into(_db.watchlistEntries)
        .insert(
          MembershipRow(
            listId: listId,
            symbol: symbol.ticker,
            position: (entries.lastOrNull?.position ?? -1) + 1,
          ),
        );
  });

  @override
  Future<void> remove(int listId, StockSymbol symbol) =>
      _db.transaction(() async {
        await (_db.delete(_db.watchlistEntries)..where(
              (row) =>
                  row.listId.equals(listId) & row.symbol.equals(symbol.ticker),
            ))
            .go();
        final entries = await _entries(listId).get();
        await _writePositions(
          listId,
          entries.map((entry) => entry.symbol).toList(),
        );
      });

  @override
  Future<void> reorder(int listId, List<StockSymbol> symbols) =>
      _db.transaction(() async {
        final entries = await _entries(listId).get();
        final requested = symbols.map((symbol) => symbol.ticker).toList();
        final members = requested.toSet();
        if (entries.length != requested.length ||
            members.length != requested.length ||
            entries.any((entry) => !members.contains(entry.symbol))) {
          throw const WatchlistFailure(
            'This watchlist changed. Try moving the stock again.',
          );
        }
        await _writePositions(listId, requested);
      });

  Selectable<MembershipRow> _entries(int listId) =>
      _db.select(_db.watchlistEntries)
        ..where((row) => row.listId.equals(listId))
        ..orderBy([(row) => OrderingTerm.asc(row.position)]);

  Future<void> _writePositions(int listId, List<String> symbols) =>
      _db.batch((batch) {
        for (final (index, symbol) in symbols.indexed) {
          batch.update(
            _db.watchlistEntries,
            WatchlistEntriesCompanion(position: Value(index)),
            where: (row) =>
                row.listId.equals(listId) & row.symbol.equals(symbol),
          );
        }
      });

  String _validatedName(String input) {
    final error = watchlistNameError(input);
    if (error != null) throw WatchlistFailure(error);
    return input.trim();
  }
}
