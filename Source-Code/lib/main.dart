import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_strings.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/backend.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final firebaseReady = await tryInitializeFirebase();
  final controller = AppController(
    prefs: prefs,
    firebaseReady: firebaseReady,
  );
  await controller.initialize();
  runApp(CostFlowApp(controller: controller));
}

class CostFlowApp extends StatefulWidget {
  const CostFlowApp({
    super.key,
    required this.controller,
    this.skipSplash = false,
  });

  final AppController controller;
  final bool skipSplash;

  @override
  State<CostFlowApp> createState() => _CostFlowAppState();
}

class _CostFlowAppState extends State<CostFlowApp> {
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
            title: 'CostFlow',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: controller.themeMode,
            locale: Locale(controller.languageCode),
            supportedLocales: const [Locale('en'), Locale('ta')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: _buildHome(context, controller),
          );
        },
      ),
    );
  }

  Widget _buildHome(BuildContext context, AppController controller) {
    if (!_splashDone) {
      return SplashScreen(
        onFinished: () {
          if (mounted) setState(() => _splashDone = true);
        },
      );
    }
    if (controller.initializing) {
      return _LoadingScreen(label: context.tr('loading'));
    }
    if (controller.loadingAccount) {
      return _LoadingScreen(label: context.tr('loading'));
    }
    if (!controller.onboardingDone) {
      return const OnboardingScreen();
    }
    if (!controller.isSignedIn) {
      return const AuthScreen();
    }
    return const HomeShell();
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CostFlowLogo(size: 72),
            const SizedBox(height: 20),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.6),
            ),
            const SizedBox(height: 12),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
