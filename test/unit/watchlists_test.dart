import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/watchlists/data/sqlite_watchlists.dart';
import 'package:trading_021/features/watchlists/domain/watchlist.dart';

void main() {
  test('mutates lists atomically and reopens ordered memberships', () async {
    final directory = await Directory.systemTemp.createTemp(
      'trading_watchlists',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/state.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    var repository = SqliteWatchlists(db);

    final favorite = (await repository.watchLists().first).single.id;
    final banking = await repository.create('  Banking  ');
    final disposable = await repository.create('Disposable');
    const reliance = StockSymbol.reliance;
    const tcs = StockSymbol.tcs;
    const infy = StockSymbol.infy;
    await repository.add(favorite, tcs);
    await repository.add(favorite, reliance);
    await repository.add(favorite, infy);
    await repository.add(banking, reliance);
    await repository.add(disposable, reliance);
    await expectLater(
      repository.add(banking, reliance),
      throwsA(isA<WatchlistFailure>()),
    );
    expect(() => repository.create('  '), throwsA(isA<WatchlistFailure>()));
    await expectLater(
      repository.rename(favorite, 'x' * 31),
      throwsA(isA<WatchlistFailure>()),
    );
    await expectLater(
      repository.reorder(favorite, [reliance]),
      throwsA(isA<WatchlistFailure>()),
    );
    await repository.reorder(favorite, [infy, reliance, tcs]);
    await repository.remove(favorite, reliance);
    await repository.rename(banking, ' Banks ');
    await repository.delete(disposable);
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    repository = SqliteWatchlists(db);
    final lists = await repository.watchLists().first;
    expect(lists.map((list) => list.name), ['Favorites', 'Banks']);
    expect(lists[0].symbols, [infy, tcs]);
    expect(lists[1].symbols, [reliance]);
    final memberships =
        await (db.select(db.watchlistEntries)..orderBy([
              (row) => OrderingTerm.asc(row.listId),
              (row) => OrderingTerm.asc(row.position),
            ]))
            .get();
    expect(memberships.map((row) => row.position), [0, 1, 0]);
    expect(memberships.any((row) => row.listId == disposable), false);
  });
}
