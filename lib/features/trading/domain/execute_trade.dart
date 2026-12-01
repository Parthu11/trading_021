import '../../../core/money/money.dart';
import 'trading.dart';

enum TradeRejection implements Exception {
  invalidQuantity('Enter a whole quantity from 1 to 10,00,000.'),
  invalidQuote('The simulated quote is unavailable. Try again.'),
  insufficientCash('Insufficient wallet balance for this order.'),
  insufficientShares('You do not hold enough shares to sell this quantity.'),
  positionLimit('This order exceeds the position limit of 10,00,000 shares.'),
  walletLimit('This order exceeds the wallet limit.');

  const TradeRejection(this.message);
  final String message;
}

typedef TradeResult = ({int balancePaise, int valuePaise, Holding? holding});

TradeResult executeTrade(TradeRequest order, int balance, Holding? position) {
  final quantity = order.quantity;
  if (quantity < 1 || quantity > maxQuantity) {
    throw TradeRejection.invalidQuantity;
  }
  if (order.pricePaise < 1 || order.pricePaise > maxQuotePaise) {
    throw TradeRejection.invalidQuote;
  }

  final value = quantity * order.pricePaise;
  final held = position?.quantity ?? 0;
  final basis = position?.basisPaise ?? 0;
  switch (order.side) {
    case TradeSide.buy:
      if (value > balance) throw TradeRejection.insufficientCash;
      if (held + quantity > maxQuantity) throw TradeRejection.positionLimit;
      return (
        balancePaise: balance - value,
        valuePaise: value,
        holding: (
          symbol: order.symbol,
          quantity: held + quantity,
          basisPaise: basis + value,
        ),
      );
    case TradeSide.sell:
      if (quantity > held) throw TradeRejection.insufficientShares;
      if (balance + value > maxWalletPaise) throw TradeRejection.walletLimit;
      final remaining = held - quantity;
      // Splitting quotient and remainder avoids multiplying the full cost basis
      // by the sold quantity before dividing.
      final soldBasis = remaining == 0
          ? basis
          : (basis ~/ held) * quantity +
                roundRatio((basis % held) * quantity, held);
      return (
        balancePaise: balance + value,
        valuePaise: value,
        holding: remaining == 0
            ? null
            : (
                symbol: order.symbol,
                quantity: remaining,
                basisPaise: basis - soldBasis,
              ),
      );
  }
}
