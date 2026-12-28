import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';

Future<void> confirmAndCall({
  required BuildContext context,
  required AppController controller,
  required String number,
  required String label,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: const Icon(
          Icons.phone_in_talk_rounded,
          color: AppColors.danger,
          size: 30,
        ),
        title: Text('Call $number?'),
        content: Text(
          'This will open your phone dialer for $label. Confirm only if you need help now.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Call $number'),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;

  final ok = await controller.callNumber(number);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not open the dialer for $number on this device.'),
      ),
    );
  }
}
