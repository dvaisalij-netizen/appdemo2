import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';

Future<void> requestLocationWithExplanation(
  BuildContext context,
  AppController controller,
) async {
  final agreed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: const Icon(Icons.my_location_rounded),
        title: const Text('Use your location?'),
        content: const Text(
          'SafeMate uses your device location only to calculate distance to places you add and to sort them by nearest. Your location stays on this device and is never uploaded. You can keep using the app without granting permission.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Continue'),
          ),
        ],
      );
    },
  );
  if (agreed != true || !context.mounted) return;

  final status = await controller.enableLocation();
  if (!context.mounted) return;

  String? message;
  switch (status) {
    case LocationStatus.available:
      message = 'Location enabled. Distances and nearest sorting are ready.';
    case LocationStatus.serviceDisabled:
      message = 'Location services are off. Turn on GPS to sort by distance.';
    case LocationStatus.permissionDenied:
      message = 'Location permission denied. You can still search manually.';
    case LocationStatus.permissionDeniedForever:
      message = 'Location permission is permanently denied. Enable it in app settings.';
    case LocationStatus.error:
      message = 'Could not get your location right now. Please try again.';
    case LocationStatus.idle:
    case LocationStatus.requesting:
      message = null;
  }

  if (status == LocationStatus.permissionDeniedForever) {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Permission needed'),
          content: const Text(
            'Open app settings to allow location access for SafeMate.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Open settings'),
            ),
          ],
        );
      },
    );
    if (openSettings == true) {
      await controller.openAppSettings();
    }
    return;
  }

  if (message != null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
