import 'package:material_ui/material_ui.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Text('Explore places', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'All places here are entered manually by you.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
