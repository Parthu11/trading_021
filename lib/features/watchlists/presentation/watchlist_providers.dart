import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/sqlite_watchlists.dart';
import '../domain/watchlist.dart';

final watchlistRepositoryProvider = Provider<WatchlistRepository>(
  (ref) => SqliteWatchlists(ref.watch(databaseProvider)),
);

final watchlistsProvider = StreamProvider<List<Watchlist>>(
  (ref) => ref.watch(watchlistRepositoryProvider).watchLists(),
  retry: (_, _) => null,
);
