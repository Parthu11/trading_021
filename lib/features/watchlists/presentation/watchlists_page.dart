import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/screen_widgets.dart';
import 'watchlist_providers.dart';

class WatchlistsPage extends ConsumerWidget {
  const WatchlistsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const ScreenTitle('Watchlists'),
      const SizedBox(height: 16),
      ref
          .watch(watchlistsProvider)
          .when(
            data: (lists) => EmptyPanel(
              icon: Icons.view_list_outlined,
              title: lists.firstOrNull?.name ?? 'No watchlists',
              message: 'Saved stocks will appear here.',
            ),
            error: (_, _) => RetryPanel(
              message: 'Watchlists could not be loaded.',
              onRetry: () => ref.invalidate(watchlistsProvider),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
    ],
  );
}
