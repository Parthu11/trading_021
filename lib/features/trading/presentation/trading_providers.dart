import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/sqlite_trading.dart';
import '../domain/trading.dart';

final tradingRepositoryProvider = Provider<TradingRepository>(
  (ref) => SqliteTrading(ref.watch(databaseProvider)),
);

final accountProvider = StreamProvider<AccountSnapshot>(
  (ref) => ref.watch(tradingRepositoryProvider).watchAccount(),
  retry: (_, _) => null,
);

final ordersProvider = StreamProvider<List<TradeOrder>>(
  (ref) => ref.watch(tradingRepositoryProvider).watchOrders(),
  retry: (_, _) => null,
);

final orderProvider = FutureProvider.autoDispose.family<TradeOrder?, int>(
  (ref, id) => ref.watch(tradingRepositoryProvider).findOrder(id),
  retry: (_, _) => null,
);
