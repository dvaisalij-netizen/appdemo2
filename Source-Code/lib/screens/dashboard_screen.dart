import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../state/app_state.dart';
import '../widgets/safety_disclaimer_banner.dart';

/// Overview dashboard displaying building stats, quick actions, and safety notice.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);

    return ListView(
      key: const Key('dashboard_screen'),
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConstants.tagline,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatTile(
                      label: 'Buildings',
                      value: '${state.buildings.length}',
                      icon: Icons.apartment,
                    ),
                    const SizedBox(width: 8),
                    _StatTile(
                      label: 'Floors',
                      value: '${state.totalFloors}',
                      icon: Icons.layers,
                    ),
                    const SizedBox(width: 8),
                    _StatTile(
                      label: 'Exits',
                      value: '${state.totalVerifiedExits}',
                      icon: Icons.exit_to_app,
                    ),
                    const SizedBox(width: 8),
                    _StatTile(
                      label: 'Plans',
                      value: '${state.plans.length}',
                      icon: Icons.route,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Quick Actions',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => state.setTabIndex(1),
              icon: const Icon(Icons.apartment),
              label: const Text('Manage Buildings'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => state.setTabIndex(2),
              icon: const Icon(Icons.map),
              label: const Text('Open Floor Map'),
            ),
            OutlinedButton.icon(
              onPressed: () => state.setTabIndex(3),
              icon: const Icon(Icons.route),
              label: const Text('Evacuation Plans'),
            ),
            OutlinedButton.icon(
              onPressed: () => state.setTabIndex(4),
              icon: const Icon(Icons.settings),
              label: const Text('Preferences'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (state.buildings.isNotEmpty) ...[
          Text(
            'Active Building Summary',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.business)),
              title: Text(state.buildings.first.name),
              subtitle: Text(
                '${state.buildings.first.floors.length} floors · '
                '${state.buildings.first.verifiedExits} verified exits',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => state.setTabIndex(1),
            ),
          ),
          const SizedBox(height: 16),
        ],
        const SafetyDisclaimerBanner(message: AppConstants.safetyNotice),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: theme.colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
