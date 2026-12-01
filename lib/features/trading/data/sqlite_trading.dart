import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../market/domain/stock.dart';
import '../domain/trading.dart';

final class SqliteTrading implements TradingRepository {
  const SqliteTrading(this._db);

  final AppDatabase _db;

  @override
  Stream<AccountSnapshot> watchAccount() {
    final wallets = _db.wallets;
    final positions = _db.positions;
    final query = _db.select(wallets).join([
      leftOuterJoin(positions, const Constant(true)),
    ])..where(wallets.id.equals(1));

    return query.watch().map((rows) {
      final balance = rows.first.readTable(wallets).balance;
      final holdings = rows.map((row) => row.readTableOrNull(positions));
      return AccountSnapshot(
        balance,
        holdings.nonNulls.map(
          (row) => (
            symbol: StockSymbol.stored(row.symbol),
            quantity: row.quantity,
            basisPaise: row.basis,
          ),
        ),
      );
    });
  }

  @override
  Stream<List<TradeOrder>> watchOrders() =>
      (_db.select(_db.orders)..orderBy([(row) => OrderingTerm.desc(row.id)]))
          .watch()
          .map((rows) => List.unmodifiable(rows.map(_order)));

  @override
  Future<TradeOrder?> findOrder(int id) async {
    final row = await (_db.select(
      _db.orders,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : _order(row);
  }

  TradeOrder _order(OrderRow row) => (
    id: row.id,
    symbol: StockSymbol.stored(row.symbol),
    side: TradeSide.values.byName(row.side),
    quantity: row.quantity,
    pricePaise: row.price,
    valuePaise: row.value,
    balancePaise: row.balance,
    filledAt: row.filledAt.toUtc(),
  );
}
