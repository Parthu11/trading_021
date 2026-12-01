import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../market/domain/stock.dart';
import '../domain/execute_trade.dart';
import '../domain/trading.dart';

final class SqliteTrading implements TradingRepository {
  const SqliteTrading(this._db);

  final AppDatabase _db;

  @override
  Future<TradeOrder> execute(TradeRequest request) => _db.transaction(() async {
    final wallet = await (_db.select(
      _db.wallets,
    )..where((row) => row.id.equals(1))).getSingle();
    final positions = _db.positions;
    final ticker = request.symbol.ticker;
    final stored = await (_db.select(
      positions,
    )..where((row) => row.symbol.equals(ticker))).getSingleOrNull();
    final position = stored == null
        ? null
        : (
            symbol: request.symbol,
            quantity: stored.quantity,
            basisPaise: stored.basis,
          );
    final result = executeTrade(request, wallet.balance, position);

    await (_db.update(_db.wallets)..where((row) => row.id.equals(1))).write(
      WalletsCompanion(balance: Value(result.balancePaise)),
    );
    final holding = result.holding;
    if (holding == null) {
      await (_db.delete(
        positions,
      )..where((row) => row.symbol.equals(ticker))).go();
    } else {
      await _db
          .into(positions)
          .insertOnConflictUpdate(
            PositionRow(
              symbol: ticker,
              quantity: holding.quantity,
              basis: holding.basisPaise,
            ),
          );
    }

    final order = await _db
        .into(_db.orders)
        .insertReturning(
          OrdersCompanion.insert(
            symbol: ticker,
            side: request.side.name,
            quantity: request.quantity,
            price: request.pricePaise,
            value: result.valuePaise,
            balance: result.balancePaise,
            filledAt: request.filledAt,
          ),
        );
    return _order(order);
  });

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
