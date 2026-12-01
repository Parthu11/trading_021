// Drift translates CHECK expressions into SQL at code generation time.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../money/money.dart';

part 'app_database.g.dart';

@DataClassName('WalletRow')
class Wallets extends Table {
  IntColumn get id => integer().check(id.equals(1))();
  IntColumn get balance =>
      integer().check(balance.isBetweenValues(0, maxWalletPaise))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PositionRow')
class Positions extends Table {
  TextColumn get symbol => text()();
  IntColumn get quantity =>
      integer().check(quantity.isBetweenValues(1, maxQuantity))();
  IntColumn get basis => integer().check(basis.isBiggerOrEqualValue(1))();

  @override
  Set<Column<Object>> get primaryKey => {symbol};
}

@DataClassName('OrderRow')
class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get symbol => text()();
  TextColumn get side => text().check(side.isIn(const ['buy', 'sell']))();
  IntColumn get quantity =>
      integer().check(quantity.isBetweenValues(1, maxQuantity))();
  IntColumn get price =>
      integer().check(price.isBetweenValues(1, maxQuotePaise))();
  IntColumn get value => integer().check(value.equalsExp(price * quantity))();
  IntColumn get balance =>
      integer().check(balance.isBetweenValues(0, maxWalletPaise))();
  DateTimeColumn get filledAt => dateTime()();
}

@DataClassName('ListRow')
class WatchlistRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 30)();
}

@DataClassName('MembershipRow')
class WatchlistEntries extends Table {
  IntColumn get listId => integer().references(
    WatchlistRecords,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get symbol => text()();
  IntColumn get position => integer().check(position.isBiggerOrEqualValue(0))();

  @override
  Set<Column<Object>> get primaryKey => {listId, symbol};
}

@DriftDatabase(
  tables: [Wallets, Positions, Orders, WatchlistRecords, WatchlistEntries],
)
final class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.local() : this(driftDatabase(name: 'trading_021'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await transaction(() async {
        await migrator.createAll();
        await into(wallets)
            .insert(const WalletRow(id: 1, balance: initialWalletPaise));
        await into(watchlistRecords)
            .insert(const WatchlistRecordsCompanion(name: Value('Favorites')));
      });
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> initialize() async {
    await (select(wallets)..where((wallet) => wallet.id.equals(1))).getSingle();
  }
}
