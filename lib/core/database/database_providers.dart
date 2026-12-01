import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.local();
  ref.onDispose(() {
    // A failed lazy open can also fail when Drift closes that connection.
    unawaited(
      database.close().onError((error, _) {
        if (kDebugMode) debugPrint('Closing local storage: $error');
      }),
    );
  });
  return database;
});

final databaseReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(databaseProvider).initialize(),
  retry: (_, _) => null,
);
