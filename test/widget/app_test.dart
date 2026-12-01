import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/app/app.dart';
import 'package:trading_021/core/database/database_providers.dart';
import 'package:trading_021/features/watchlists/domain/watchlist.dart';
import 'package:trading_021/features/watchlists/presentation/watchlist_providers.dart';

void main() {
  testWidgets('shell uses real tab routes and exposes empty views', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseReadyProvider.overrideWith((_) async {}),
          watchlistRepositoryProvider.overrideWithValue(_EmptyWatchlists()),
        ],
        child: const TradingApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No watchlists'), findsOneWidget);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Market'));
    await tester.pumpAndSettle();
    expect(find.text('Live Market'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Holdings'));
    await tester.pumpAndSettle();
    expect(find.text('No holdings yet'), findsOneWidget);
  });
}

class _EmptyWatchlists implements WatchlistRepository {
  @override
  Stream<List<Watchlist>> watchLists() => Stream.value(const []);
}
