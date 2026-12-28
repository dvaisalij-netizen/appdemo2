import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/emergency_actions.dart';
import '../widgets/location_actions.dart';
import '../widgets/safe_mate_logo.dart';
import 'emergency_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _locationSummary(AppController controller) {
    if (controller.currentLocation != null) {
      final location = controller.currentLocation!;
      return 'Location active (${location.latitude.toStringAsFixed(3)}, ${location.longitude.toStringAsFixed(3)})';
    }
    switch (controller.locationStatus) {
      case LocationStatus.requesting:
        return 'Requesting location permission…';
      case LocationStatus.serviceDisabled:
        return 'Location services are turned off on this device.';
      case LocationStatus.permissionDenied:
        return 'Permission denied. You can still use manual search.';
      case LocationStatus.permissionDeniedForever:
        return 'Permission permanently denied. Enable it in app settings.';
      case LocationStatus.error:
        return 'Could not get location. Please try again.';
      case LocationStatus.idle:
      case LocationStatus.available:
        return 'Optional. Used only for distances and nearest-first sorting.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    final isDark = controller.themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
        children: [
          Text('Profile', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const SafeMateLogo(size: 62),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SafeMate',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Personal safety companion. No account needed — your data stays on this device.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.location_on_rounded,
                  value: '${controller.places.length}',
                  label: 'Places added',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.bookmark_rounded,
                  value: '${controller.savedCount}',
                  label: 'Saved places',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Location', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.my_location_rounded,
                        color: AppColors.purple,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _locationSummary(controller),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (controller.currentLocation == null)
                        Expanded(
                          child: FilledButton(
                            key: const Key('profile-use-location'),
                            onPressed: () => requestLocationWithExplanation(
                              context,
                              controller,
                            ),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                            child: const FlexibleButtonContent(
                              icon: Icons.near_me_rounded,
                              label: 'Use my location',
                            ),
                          ),
                        )
                      else ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => requestLocationWithExplanation(
                              context,
                              controller,
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                            child: const FlexibleButtonContent(
                              icon: Icons.refresh_rounded,
                              label: 'Refresh',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: controller.clearLocation,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                            child: const FlexibleButtonContent(
                              icon: Icons.location_off_outlined,
                              label: 'Clear',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Appearance', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              value: isDark,
              onChanged: (value) => controller.setThemeMode(
                value ? ThemeMode.dark : ThemeMode.light,
              ),
              secondary: const Icon(Icons.dark_mode_rounded),
              title: const Text('Dark theme'),
              subtitle: const Text(
                'Switch between the light and navy dark palette.',
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Emergency & safety', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.health_and_safety_rounded,
                    color: AppColors.pink,
                  ),
                  title: const Text('Emergency information'),
                  subtitle: const Text(
                    'Safety contacts and practical guidance',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EmergencyScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  key: const Key('profile-call-112'),
                  leading: const Icon(
                    Icons.phone_in_talk_rounded,
                    color: AppColors.danger,
                  ),
                  title: const Text('Call 112'),
                  subtitle: const Text(
                    'Confirmation is required before dialing',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => confirmAndCall(
                    context: context,
                    controller: controller,
                    number: '112',
                    label: 'all-in-one emergency services',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('About your data', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(
                    icon: Icons.storage_rounded,
                    text: 'Places, notes and bookmarks are stored permanently in SQLite on this device.',
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.edit_location_alt_rounded,
                    text: 'Storage starts empty. Every place is entered manually by you — no demo data or predefined places.',
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.lock_outline_rounded,
                    text: 'Location is optional and never uploaded. No account, analytics or tracking.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.purple),
            const SizedBox(height: 10),
            Text(value, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 2),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.purple),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}
