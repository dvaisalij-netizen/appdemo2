import 'package:material_ui/material_ui.dart';

import 'data/repository_factory.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/launch_service.dart';
import 'services/location_service.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(
    repository: createPlaceRepository(),
    locationService: GeolocatorLocationService(),
    launchService: UrlLaunchService(),
  );
  await controller.initialize();
  runApp(SafeMateApp(controller: controller));
}

class SafeMateApp extends StatefulWidget {
  const SafeMateApp({
    super.key,
    required this.controller,
    this.skipSplash = false,
  });

  final AppController controller;
  final bool skipSplash;

  @override
  State<SafeMateApp> createState() => _SafeMateAppState();
}

class _SafeMateAppState extends State<SafeMateApp> {
  late bool _splashDone;

  @override
  void initState() {
    super.initState();
    _splashDone = widget.skipSplash;
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AppControllerScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'SafeMate',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: controller.themeMode,
            home: _buildHome(controller),
          );
        },
      ),
    );
  }

  Widget _buildHome(AppController controller) {
    if (!_splashDone) {
      return SplashScreen(
        onFinished: () {
          if (mounted) setState(() => _splashDone = true);
        },
      );
    }
    if (controller.initialError != null && !controller.initialized) {
      return _StartupErrorScreen(controller: controller);
    }
    if (!controller.onboardingDone) {
      return const OnboardingScreen();
    }
    return const HomeShell();
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: AppColors.danger,
              ),
              const SizedBox(height: 16),
              Text(
                'SafeMate could not start',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                controller.initialError ??
                    'Something went wrong while opening local storage.',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: controller.initialize,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
