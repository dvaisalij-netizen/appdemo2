import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/emergency_actions.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  static const _contacts = [
    _EmergencyContact('112', 'All-in-one emergency number'),
    _EmergencyContact('100', 'Police'),
    _EmergencyContact('101', 'Fire and rescue'),
    _EmergencyContact('102', 'Ambulance'),
    _EmergencyContact('1091', 'Women helpline'),
    _EmergencyContact('1098', 'Child helpline'),
    _EmergencyContact('1930', 'Cyber fraud helpline'),
  ];

  static const _guidance = [
    'Stay calm and move to a well-lit, public place if it is safe to do so.',
    'Share your exact area or your saved coordinates with the operator.',
    'Use the map button on a saved place to navigate there when coordinates are available.',
    'Keep your phone charged and tell someone you trust where you are going.',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency information')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.pinkGradient,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: AppColors.pink.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Icon(
                    Icons.sos_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Emergency? Call 112',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'SafeMate asks for confirmation before opening your phone dialer. Nothing is dialed automatically.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('emergency-call-112'),
                    onPressed: () => confirmAndCall(
                      context: context,
                      controller: controller,
                      number: '112',
                      label: 'all-in-one emergency services',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.navy,
                      minimumSize: const Size(0, 50),
                    ),
                    icon: const Icon(Icons.call_rounded),
                    label: const Text('Call 112'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('Useful safety contacts', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap a number to open your dialer after confirming.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < _contacts.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.pink.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.phone_rounded,
                        color: AppColors.pink,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      _contacts[i].number,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(_contacts[i].label),
                    trailing: const Icon(Icons.call_outlined),
                    onTap: () => confirmAndCall(
                      context: context,
                      controller: controller,
                      number: _contacts[i].number,
                      label: _contacts[i].label,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('Safety guidance', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (var i = 0; i < _guidance.length; i++) ...[
                    if (i > 0) const Divider(height: 22),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.purple.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: AppColors.purple,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _guidance[i],
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyContact {
  const _EmergencyContact(this.number, this.label);

  final String number;
  final String label;
}
