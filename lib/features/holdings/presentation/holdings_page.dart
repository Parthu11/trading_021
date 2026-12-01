import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/screen_widgets.dart';

class HoldingsPage extends StatelessWidget {
  const HoldingsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const ScreenTitle('Holdings'),
      const SizedBox(height: 16),
      EmptyPanel(
        icon: Icons.work_outline_rounded,
        title: 'No holdings yet',
        message: 'Your open stock positions will appear here.',
        action: FilledButton(
          onPressed: () => context.go('/market'),
          child: const Text('Explore market'),
        ),
      ),
    ],
  );
}
