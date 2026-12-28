import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Text('Profile', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Settings and safety information will live here.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
