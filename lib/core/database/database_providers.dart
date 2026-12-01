import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.local();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final databaseReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(databaseProvider).initialize(),
  retry: (_, _) => null,
);
