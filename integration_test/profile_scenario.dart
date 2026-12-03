import 'dart:convert';
import 'dart:developer' show Timeline;
import 'dart:math' as math;
import 'dart:ui' show FramePhase, FrameTiming, PlatformDispatcher;

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/app/app.dart';
import 'package:trading_021/core/database/app_database.dart';
import 'package:trading_021/core/database/database_providers.dart';
import 'package:trading_021/features/holdings/presentation/portfolio_providers.dart';
import 'package:trading_021/features/market/domain/quote.dart';
import 'package:trading_021/features/market/domain/stock.dart';
import 'package:trading_021/features/market/presentation/market_providers.dart';
import 'package:trading_021/features/trading/data/sqlite_trading.dart';
import 'package:trading_021/features/trading/domain/trading.dart';
import 'package:trading_021/features/watchlists/data/sqlite_watchlists.dart';

const _window = Duration(seconds: 31);
const _watchlistKey = PageStorageKey('watchlist-scroll');
const _marketKey = PageStorageKey('market-scroll');
const _holdingsKey = PageStorageKey('holdings-scroll');
const _ticketKey = ValueKey('ticket-scroll');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  testWidgets('profile all four screens with all ten stocks held', (
    tester,
  ) async {
    expect(
      kProfileMode,
      true,
      reason: 'Run the scenario with flutter drive --profile.',
    );
    final db = AppDatabase(NativeDatabase.memory());
    final trading = SqliteTrading(db);
    final watchlists = SqliteWatchlists(db);
    final listId = (await watchlists.watchLists().first).single.id;
    for (final stock in StockSymbol.values) {
      await watchlists.add(listId, stock);
      await trading.execute((
        symbol: stock,
        side: TradeSide.buy,
        quantity: 1,
        pricePaise: stock.openPaise,
        filledAt: DateTime.now().toUtc(),
      ));
    }
    expect((await trading.watchAccount().first).holdings, hasLength(10));
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final scenario = _ProfileScenario(tester, container);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TradingApp(),
      ),
    );
    await scenario.waitFor(find.byKey(_watchlistKey));

    final results = <Map<String, Object>>[];
    for (final rate in MarketRate.values) {
      await scenario.tab('Market');
      await scenario.resetScroll(_marketKey);
      await scenario.tap(find.byTooltip('Change tick rate'));
      await scenario.tap(
        find.text('${rate.label} · ${rate.perStock} ticks/s per stock'),
      );
      expect(container.read(marketRateProvider), rate);

      await scenario.tab('Watchlists');
      results.add(await scenario.measure('Watchlists', _watchlistKey, rate));
      await scenario.tab('Market');
      results.add(await scenario.measure('Market', _marketKey, rate));
      await scenario.tab('Holdings');
      results.add(await scenario.measure('Holdings', _holdingsKey, rate));
      await scenario.tab('Watchlists');
      await scenario.resetScroll(_watchlistKey);
      await scenario.tap(find.text('RELIANCE'));
      await scenario.tap(find.byTooltip('Increase quantity'));
      results.add(
        await scenario.measure(
          'Ticket',
          _ticketKey,
          rate,
          submit: scenario.submitOrder,
        ),
      );
      await scenario.tap(
        find.descendant(
          of: find.widgetWithText(AppBar, 'Order details'),
          matching: find.byType(BackButton),
        ),
      );
    }
    expect(await db.select(db.orders).get(), hasLength(12));
    expect(await db.select(db.positions).get(), hasLength(10));
    binding.reportData = {'windows': results};
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    container.dispose();
    await db.close();
  }, timeout: const Timeout(Duration(minutes: 12)));
}

class _ProfileScenario {
  _ProfileScenario(this.tester, this.container);

  final WidgetTester tester;
  final ProviderContainer container;

  Future<void> waitFor(Finder finder) async {
    final start = Stopwatch()..start();
    while (finder.evaluate().isEmpty &&
        start.elapsed < const Duration(seconds: 15)) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(finder, findsWidgets);
  }

  Future<void> tap(Finder finder) async {
    await waitFor(finder);
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pump();
    }
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 450));
  }

  Future<void> tab(String label) =>
      tap(find.widgetWithText(NavigationDestination, label));

  Finder _scrollable(Key key) => find
      .descendant(of: find.byKey(key), matching: find.byType(Scrollable))
      .first;

  ScrollPosition _position(Key key) =>
      tester.state<ScrollableState>(_scrollable(key)).position;

  Future<void> resetScroll(Key key) async {
    await waitFor(find.byKey(key));
    final position = _position(key);
    position.jumpTo(position.minScrollExtent);
    await tester.pump();
  }

  Future<int> submitOrder() async {
    final position = _position(_ticketKey);
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    final submit = find.byKey(const ValueKey('submit-order')).hitTestable();
    await waitFor(submit);
    final latency = Stopwatch()..start();
    await tester.tap(submit);
    await waitFor(find.text('Order filled'));
    return latency.elapsedMilliseconds;
  }

  Future<Map<String, Object>> measure(
    String screen,
    Key key,
    MarketRate rate, {
    Future<int> Function()? submit,
  }) async {
    await resetScroll(key);
    await tester.pump(const Duration(seconds: 2));
    final feed = container.read(marketFeedProvider);
    final refresh = PlatformDispatcher.instance.views.first.display.refreshRate;
    expect(refresh, greaterThan(0));
    final scroll = _scrollable(key);
    final position = _position(key);
    var direction = -1.0;
    var gestures = 0;
    var orderingChanges = 0;
    final order = screen == 'Holdings'
        ? container.listen(holdingOrderProvider, (_, _) => orderingChanges++)
        : null;
    final timings = <FrameTiming>[];
    final collect = timings.addAll;
    SchedulerBinding.instance.addTimingsCallback(collect);
    final initialTicks = feed.current.revision;
    final from = Timeline.now;
    final stopwatch = Stopwatch()..start();
    int? confirmationMs;
    late final int to;
    late final int ticks;
    try {
      while (stopwatch.elapsed < _window) {
        final bounds = tester.getRect(scroll);
        if (position.maxScrollExtent > position.minScrollExtent) {
          await tester.timedDragFrom(
            Offset(bounds.right - 23, bounds.center.dy),
            Offset(0, direction * math.min(210, bounds.height * 0.36)),
            const Duration(milliseconds: 400),
          );
          direction = -direction;
          gestures++;
        }
        await tester.pump(const Duration(milliseconds: 280));
      }
      if (submit != null) confirmationMs = await submit();
      stopwatch.stop();
      to = Timeline.now;
      ticks = feed.current.revision - initialTicks;
      // Timing batches arrive asynchronously in profile mode.
      await tester.pump(const Duration(milliseconds: 1100));
    } finally {
      order?.close();
      SchedulerBinding.instance.removeTimingsCallback(collect);
    }
    final measured = timings.where((frame) {
      final time = frame.timestampInMicroseconds(FramePhase.vsyncStart);
      return time >= from && time <= to;
    }).toList();
    expect(measured, isNotEmpty);
    expect(
      gestures,
      greaterThan(0),
      reason: '$screen must scroll within the measured window.',
    );
    final budgetMicros = Duration.microsecondsPerSecond / refresh;
    final seconds =
        stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond;
    final result = <String, Object>{
      'screen': screen,
      'rate': rate.name,
      'seconds': seconds,
      'refresh_hz': refresh,
      'ticks': ticks,
      'ticks_per_second': ticks / seconds,
      'frames': measured.length,
      'scroll_gestures': gestures,
      'sort_changes': orderingChanges,
      'submit_to_confirmation_ms': ?confirmationMs,
      'build_ms': _statistics(measured.map((frame) => frame.buildDuration)),
      'raster_ms': _statistics(measured.map((frame) => frame.rasterDuration)),
      'over_budget_stage': measured
          .where(
            (frame) =>
                frame.buildDuration.inMicroseconds > budgetMicros ||
                frame.rasterDuration.inMicroseconds > budgetMicros,
          )
          .length,
      'over_budget_total_span': measured
          .where((frame) => frame.totalSpan.inMicroseconds > budgetMicros)
          .length,
    };
    debugPrint('021_PROFILE ${jsonEncode(result)}');
    return result;
  }
}

Map<String, double> _statistics(Iterable<Duration> durations) {
  final samples = durations.map((value) => value.inMicroseconds).toList()
    ..sort();
  double percentile(double fraction) =>
      samples[math.max(0, (samples.length * fraction).ceil() - 1)] /
      Duration.microsecondsPerMillisecond;
  return {
    'p50': percentile(0.5),
    'p95': percentile(0.95),
    'max': percentile(1),
  };
}
