import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database_providers.dart';
import '../core/widgets/screen_widgets.dart';
import 'router.dart';
import 'theme/trading_theme.dart';

class TradingApp extends ConsumerWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
