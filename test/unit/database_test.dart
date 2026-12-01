import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/core/money/money.dart';
import 'package:trading_021/features/trading/data/sqlite_trading.dart';
import 'package:trading_021/features/watchlists/data/sqlite_watchlists.dart';

void main() {
  test('initializes schema and seeds only on the first file open', () async {
    final directory = await Directory.systemTemp.createTemp('trading_021_db');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/test.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.initialize();
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      1,
    );
    final account = await SqliteTrading(db).watchAccount().first;
    expect(account.balancePaise, initialWalletPaise);
    expect(account.holdings, isEmpty);
    expect(await SqliteTrading(db).watchOrders().first, isEmpty);
    expect(
      (await SqliteWatchlists(db).watchLists().first).single.name,
      'Favorites',
    );
    await db
        .update(db.wallets)
        .write(const WalletsCompanion(balance: Value(0)));
    await db.delete(db.watchlistRecords).go();
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await db.initialize();
    expect((await SqliteTrading(db).watchAccount().first).balancePaise, 0);
    expect(await SqliteWatchlists(db).watchLists().first, isEmpty);
  });

  test('rolls back a transaction and enforces referential integrity', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.initialize();
    final wallet = initialWalletPaise - 10;
    await expectLater(
      db.transaction(() async {
        await db
            .update(db.wallets)
            .write(WalletsCompanion(balance: Value(wallet)));
        await db
            .into(db.watchlistEntries)
            .insert(
              const MembershipRow(listId: 999, symbol: 'TCS', position: 0),
            );
      }),
      throwsA(isA<Exception>()),
    );
    expect(
      (await SqliteTrading(db).watchAccount().first).balancePaise,
      initialWalletPaise,
    );
  });
}
