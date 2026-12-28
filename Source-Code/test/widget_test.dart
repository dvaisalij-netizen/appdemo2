import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safemate/main.dart';
import 'package:safemate/state/app_controller.dart';

import 'test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemoryPlaceRepository repository;
  late FakeLocationService locationService;
  late FakeLaunchService launchService;
  late AppController controller;

  void configureView(WidgetTester tester, {Size size = const Size(500, 1400)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> prepare({bool onboardingDone = true}) async {
    repository = MemoryPlaceRepository();
    locationService = FakeLocationService();
    launchService = FakeLaunchService();
    if (onboardingDone) {
      await repository.setOnboardingDone(true);
    }
    controller = AppController(
      repository: repository,
      locationService: locationService,
      launchService: launchService,
    );
    addTearDown(controller.dispose);
    await controller.initialize();
  }

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      SafeMateApp(controller: controller, skipSplash: true),
    );
    await tester.pumpAndSettle();
  }

  Finder navLabel(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  testWidgets(
    'onboarding shows safety features and finishes with Get Started',
    (tester) async {
      configureView(tester);
      await prepare(onboardingDone: false);
      await pumpApp(tester);

      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Find safety around you'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Know what is nearby'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Help is one tap away'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(controller.onboardingDone, isTrue);
      expect(navLabel('Home'), findsOneWidget);
      expect(find.textContaining('Find a safe place'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('bottom navigation switches between the four main tabs', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    await pumpApp(tester);

    expect(find.text('SafeMate'), findsWidgets);
    expect(navLabel('Home'), findsOneWidget);
    expect(navLabel('Explore'), findsOneWidget);
    expect(navLabel('Saved Places'), findsOneWidget);
    expect(navLabel('Profile'), findsOneWidget);

    await tester.tap(navLabel('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore places'), findsOneWidget);

    await tester.tap(navLabel('Saved Places'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Places'), findsWidgets);

    await tester.tap(navLabel('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
