import '../features/market/domain/stock.dart';
import '../features/trading/domain/trading.dart';

String ticketLocation(StockSymbol symbol, {TradeSide side = TradeSide.buy}) =>
    '/trade/${symbol.ticker}?side=${side.name}';

String orderLocation(int id) => '/orders/$id';
