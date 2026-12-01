import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money.dart';
import '../../market/domain/stock.dart';
import '../../market/presentation/market_providers.dart';
import '../domain/execute_trade.dart';
import '../domain/trading.dart';
import 'trading_providers.dart';

typedef TicketArgs = ({StockSymbol symbol, TradeSide initialSide});
typedef TicketState = ({
  TradeSide side,
  String quantity,
  String? error,
  bool saving,
  bool filled,
});

final ticketClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

final ticketProvider = NotifierProvider.autoDispose
    .family<TicketController, TicketState, TicketArgs>(TicketController.new);

class TicketController extends Notifier<TicketState> {
  TicketController(this.ticket);

  final TicketArgs ticket;

  @override
  TicketState build() => (
    side: ticket.initialSide,
    quantity: '1',
    error: null,
    saving: false,
    filled: false,
  );

  void selectSide(TradeSide side) {
    if (state.saving || state.filled) return;
    state = (
      side: side,
      quantity: state.quantity,
      error: null,
      saving: false,
      filled: false,
    );
  }

  void setQuantity(String text) {
    if (state.saving || state.filled) return;
    state = (
      side: state.side,
      quantity: text,
      error: null,
      saving: false,
      filled: false,
    );
  }

  Future<TradeOrder?> submit() async {
    final ticketState = state;
    if (ticketState.saving || ticketState.filled) return null;
    final quantity = parseQuantity(ticketState.quantity);
    if (quantity == null) {
      _setResult(error: TradeRejection.invalidQuantity.message);
      return null;
    }

    // Read the feed directly so a queued UI rebuild cannot delay the fill quote.
    final quote = ref.read(marketFeedProvider).current[ticket.symbol];
    final request = (
      symbol: ticket.symbol,
      side: ticketState.side,
      quantity: quantity,
      pricePaise: quote.pricePaise,
      filledAt: ref.read(ticketClockProvider)().toUtc(),
    );
    final repository = ref.read(tradingRepositoryProvider);
    state = (
      side: request.side,
      quantity: ticketState.quantity,
      error: null,
      saving: true,
      filled: false,
    );
    try {
      final order = await repository.execute(request);
      if (ref.mounted) _setResult(filled: true);
      return order;
    } on TradeRejection catch (rejection) {
      if (ref.mounted) _setResult(error: rejection.message);
    } catch (_) {
      if (ref.mounted) {
        _setResult(error: 'Could not save the order. Please try again.');
      }
    }
    return null;
  }

  void _setResult({String? error, bool filled = false}) {
    state = (
      side: state.side,
      quantity: state.quantity,
      error: error,
      saving: false,
      filled: filled,
    );
  }
}
