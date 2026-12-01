import '../../market/domain/stock.dart';

enum TradeSide {
  buy('Buy'),
  sell('Sell');

  const TradeSide(this.label);
  final String label;
}

typedef Holding = ({StockSymbol symbol, int quantity, int basisPaise});

typedef TradeOrder = ({
  int id,
  StockSymbol symbol,
  TradeSide side,
  int quantity,
  int pricePaise,
  int valuePaise,
  int balancePaise,
  DateTime filledAt,
});

final class AccountSnapshot {
  AccountSnapshot(this.balancePaise, Iterable<Holding> positions)
    : holdings = Map.unmodifiable({
        for (final position in positions) position.symbol: position,
      });

  final int balancePaise;
  final Map<StockSymbol, Holding> holdings;
}

abstract interface class TradingRepository {
  Future<TradeOrder> execute(TradeRequest request);
  Stream<AccountSnapshot> watchAccount();
  Stream<List<TradeOrder>> watchOrders();
  Future<TradeOrder?> findOrder(int id);
}

typedef TradeRequest = ({
  StockSymbol symbol,
  TradeSide side,
  int quantity,
  int pricePaise,
  DateTime filledAt,
});
