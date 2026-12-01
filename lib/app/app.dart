import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database_providers.dart';
import '../core/widgets/screen_widgets.dart';
import '../features/market/presentation/market_providers.dart';
import 'router.dart';
import 'theme/trading_theme.dart';

class TradingApp extends ConsumerStatefulWidget {
  const TradingApp({super.key});

  @override
  ConsumerState<TradingApp> createState() => _TradingAppState();
}

class _TradingAppState extends ConsumerState<TradingApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final feed = ref.read(marketFeedProvider);
    void updateActivity(AppLifecycleState? state) {
      feed.setActive(
        state == null ||
            state == AppLifecycleState.resumed ||
            state == AppLifecycleState.inactive,
      );
    }

    updateActivity(WidgetsBinding.instance.lifecycleState);
    _lifecycle = AppLifecycleListener(onStateChange: updateActivity);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = tradingTheme();
    return MaterialApp.router(
      title: '021 Trading App',
      debugShowCheckedModeBanner: false,
      theme: theme,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => ref
          .watch(databaseReadyProvider)
          .when(
            data: (_) => child!,
            loading: () => const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Opening local storage',
                ),
              ),
            ),
            error: (_, _) => Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: RetryPanel(
                      message: 'Local storage could not be opened.',
                      onRetry: () => ref.invalidate(databaseProvider),
                    ),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
