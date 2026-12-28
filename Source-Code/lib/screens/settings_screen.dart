import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../state/app_state.dart';

/// Preferences screen for theme, language, and safety guidelines.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = state.themeMode == ThemeMode.dark;

    return ListView(
      key: const Key('settings_screen'),
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: SwitchListTile(
            title: const Text('Dark Theme'),
            subtitle: const Text('Switch between light and dark appearance'),
            value: isDark,
            onChanged: (enabled) =>
                state.setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            subtitle: Text(
              state.languageCode == 'ta' ? 'தமிழ் (Tamil)' : 'English',
            ),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'en', label: Text('EN')),
                ButtonSegment(value: 'ta', label: Text('TA')),
              ],
              selected: {state.languageCode},
              onSelectionChanged: (selection) {
                state.setLanguageCode(selection.first);
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About EvacuationFlow'),
            subtitle: const Text(AppConstants.tagline),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: AppConstants.appName,
                applicationVersion: '1.0.0',
                children: const [Text(AppConstants.safetyNotice)],
              );
            },
          ),
        ),
      ],
    );
  }
}
