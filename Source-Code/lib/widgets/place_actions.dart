import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

Future<bool> confirmDeletePlace(
  BuildContext context,
  AppController controller,
  SafePlace place,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.danger,
          size: 30,
        ),
        title: const Text('Delete this place?'),
        content: Text(
          '"${place.name}" and its personal note will be permanently removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return false;

  final ok = await controller.deletePlace(place.id!);
  if (!context.mounted) return false;
  if (!ok) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(controller.actionError ?? 'Could not delete this place.'),
      ),
    );
    return false;
  }
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('Deleted "${place.name}".')));
  return true;
}
