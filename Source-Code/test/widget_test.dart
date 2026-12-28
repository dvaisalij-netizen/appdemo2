import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safemate/main.dart';
import 'package:safemate/models/place.dart';
import 'package:safemate/services/location_service.dart';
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

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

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
      expect(find.text('Emergency access'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('home dashboard, categories and bottom navigation render empty', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    await pumpApp(tester);

    expect(find.text('SafeMate'), findsWidgets);
    expect(find.text('Emergency access'), findsOneWidget);
    expect(find.text('Nearby categories'), findsOneWidget);
    expect(find.text('Police Booth'), findsOneWidget);
    expect(find.text('Help Desk'), findsOneWidget);
    expect(find.text('Well-Lit Public Place'), findsOneWidget);
    expect(find.text('No places yet'), findsOneWidget);
    expect(navLabel('Home'), findsOneWidget);
    expect(navLabel('Explore'), findsOneWidget);
    expect(navLabel('Saved Places'), findsOneWidget);
    expect(navLabel('Profile'), findsOneWidget);

    await tester.tap(navLabel('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore places'), findsOneWidget);
    expect(find.text('No places yet'), findsOneWidget);

    await tester.tap(navLabel('Saved Places'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Places'), findsWidgets);

    await tester.tap(navLabel('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home category tile opens filtered explore tab', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    await controller.addPlace(
      makePlace(
        name: 'Central Police Booth',
        category: PlaceCategory.policeBooth,
        updatedAt: 100,
      ),
    );
    await controller.addPlace(
      makePlace(
        name: 'Bright Park Help Desk',
        area: 'Cubbon Park',
        category: PlaceCategory.helpDesk,
        updatedAt: 200,
      ),
    );
    await pumpApp(tester);

    expect(find.text('Your places'), findsOneWidget);
    expect(find.text('2 saved on this device'), findsOneWidget);

    await tester.tap(find.text('Help Desk').first);
    await tester.pumpAndSettle();
    expect(find.text('Explore places'), findsOneWidget);
    expect(find.text('Bright Park Help Desk'), findsOneWidget);
    expect(find.text('Central Police Booth'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('emergency 112 requires confirmation before opening dialer', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('home-call-112')));
    await tester.pumpAndSettle();
    expect(find.text('Call 112?'), findsOneWidget);
    expect(launchService.launched, isEmpty);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(launchService.launched, isEmpty);

    await tester.tap(find.byKey(const Key('home-call-112')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Call 112'),
      ),
    );
    await tester.pumpAndSettle();
    expect(launchService.launched, hasLength(1));
    expect(launchService.launched.single.toString(), 'tel:112');

    await tester.tap(find.byTooltip('Emergency information'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency? Call 112'), findsOneWidget);
    expect(find.text('1091'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('manual place form validates, saves, edits and deletes', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    await pumpApp(tester);

    await tester.tap(navLabel('Explore'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('explore-add-place')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('place-save-button')));
    await tester.pump();
    expect(find.text('Please enter a place name.'), findsOneWidget);
    expect(find.text('Please enter an area name.'), findsOneWidget);
    expect(find.text('Please enter an address.'), findsOneWidget);
    expect(find.text('Please enter the opening hours.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('place-name-field')),
      'Central Police Booth',
    );
    await tester.enterText(
      find.byKey(const Key('place-area-field')),
      'MG Road',
    );
    await tester.enterText(
      find.byKey(const Key('place-address-field')),
      '12 Main Street',
    );
    await tester.enterText(
      find.byKey(const Key('place-hours-field')),
      'Open 24 hours',
    );
    await tester.enterText(
      find.byKey(const Key('place-latitude-field')),
      '12.9716',
    );
    await tester.enterText(
      find.byKey(const Key('place-longitude-field')),
      '77.5946',
    );
    await tester.enterText(
      find.byKey(const Key('place-notes-field')),
      'Ask at the front counter',
    );
    await tester.ensureVisible(find.byKey(const Key('place-save-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('place-save-button')));
    await tester.pumpAndSettle();

    expect(controller.places, hasLength(1));
    expect(controller.places.single.name, 'Central Police Booth');
    expect(controller.places.single.notes, 'Ask at the front counter');
    expect(find.text('Central Police Booth'), findsOneWidget);

    await tester.tap(find.text('Central Police Booth'));
    await tester.pumpAndSettle();
    expect(find.text('Place details'), findsOneWidget);
    expect(find.text('12 Main Street'), findsOneWidget);
    expect(find.text('Open 24 hours'), findsOneWidget);
    expect(find.text('12.97160, 77.59460'), findsOneWidget);

    await tester.tap(find.byKey(const Key('details-toggle-saved')));
    await tester.pumpAndSettle();
    expect(controller.savedCount, 1);

    await tapVisible(tester, find.byKey(const Key('details-edit-note')));
    await tester.enterText(
      find.byKey(const Key('note-field')),
      'Useful at night',
    );
    await tester.tap(find.byKey(const Key('note-save-button')));
    await tester.pumpAndSettle();
    expect(controller.places.single.notes, 'Useful at night');
    expect(find.text('Useful at night'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('details-open-map')));
    expect(launchService.launched.any((uri) => uri.scheme == 'geo'), isTrue);

    await tapVisible(tester, find.byKey(const Key('details-edit-place')));
    await tester.enterText(
      find.byKey(const Key('place-name-field')),
      'Updated Police Booth',
    );
    await tester.ensureVisible(find.byKey(const Key('place-save-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('place-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Updated Police Booth'), findsWidgets);

    await tapVisible(tester, find.byKey(const Key('details-delete-place')));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.places, isEmpty);
    expect(find.text('No places yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('explore search and category filter narrow the place list', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    await controller.addPlace(
      makePlace(
        name: 'Central Police Booth',
        area: 'MG Road',
        category: PlaceCategory.policeBooth,
        updatedAt: 100,
      ),
    );
    await controller.addPlace(
      makePlace(
        name: 'Bright Park Help Desk',
        area: 'Cubbon Park',
        category: PlaceCategory.helpDesk,
        updatedAt: 200,
      ),
    );
    await pumpApp(tester);

    await tester.tap(navLabel('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Central Police Booth'), findsOneWidget);
    expect(find.text('Bright Park Help Desk'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('explore-search-field')),
      'cubbon',
    );
    await tester.pumpAndSettle();
    expect(find.text('Central Police Booth'), findsNothing);
    expect(find.text('Bright Park Help Desk'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('explore-search-field')),
      '',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Police Booth'));
    await tester.pumpAndSettle();
    expect(find.text('Central Police Booth'), findsOneWidget);
    expect(find.text('Bright Park Help Desk'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'coordinates require both values and invalid latitude is blocked',
    (tester) async {
      configureView(tester);
      await prepare();
      await pumpApp(tester);

      await tester.tap(navLabel('Explore'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('explore-add-place')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('place-name-field')), 'Desk');
      await tester.enterText(find.byKey(const Key('place-area-field')), 'Area');
      await tester.enterText(
        find.byKey(const Key('place-address-field')),
        'Road',
      );
      await tester.enterText(
        find.byKey(const Key('place-hours-field')),
        '9 to 5',
      );
      await tester.enterText(
        find.byKey(const Key('place-latitude-field')),
        '12.9',
      );
      await tester.ensureVisible(find.byKey(const Key('place-save-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('place-save-button')));
      await tester.pump();
      expect(
        find.text('Enter both latitude and longitude, or leave both empty.'),
        findsOneWidget,
      );
      expect(controller.places, isEmpty);

      await tester.enterText(
        find.byKey(const Key('place-latitude-field')),
        '200',
      );
      await tester.enterText(
        find.byKey(const Key('place-longitude-field')),
        '77.5',
      );
      await tester.tap(find.byKey(const Key('place-save-button')));
      await tester.pump();
      expect(find.text('Enter a latitude from -90 to 90.'), findsOneWidget);
      expect(controller.places, isEmpty);
    },
  );

  testWidgets('saved places screen searches, removes and deletes bookmarks', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    await controller.addPlace(
      makePlace(
        name: 'Park View Help Desk',
        area: 'Indiranagar',
        isSaved: true,
        updatedAt: 100,
      ),
    );
    await controller.addPlace(
      makePlace(
        name: 'Night Market Police Booth',
        area: 'Shivajinagar',
        category: PlaceCategory.policeBooth,
        isSaved: false,
        updatedAt: 200,
      ),
    );
    await pumpApp(tester);

    await tester.tap(navLabel('Saved Places'));
    await tester.pumpAndSettle();
    expect(find.text('Park View Help Desk'), findsOneWidget);
    expect(find.text('Night Market Police Booth'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('saved-search-field')),
      'nowhere',
    );
    await tester.pumpAndSettle();
    expect(find.text('No saved places match'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('saved-search-field')),
      'indiranagar',
    );
    await tester.pumpAndSettle();
    expect(find.text('Park View Help Desk'), findsOneWidget);

    await tester.tap(find.byTooltip('Saved place options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete place'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.places, hasLength(1));
    expect(find.text('No saved places yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('optional location explanation enables nearest sorting', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    locationService
      ..permission = LocationPermissionState.denied
      ..requestResult = LocationPermissionState.granted
      ..position = const GeoPoint(latitude: 12.9716, longitude: 77.5946);
    await controller.addPlace(
      makePlace(
        name: 'Far Booth',
        latitude: 13.0,
        longitude: 77.6,
        updatedAt: 100,
      ),
    );
    await controller.addPlace(
      makePlace(
        name: 'Near Booth',
        latitude: 12.9720,
        longitude: 77.5946,
        updatedAt: 50,
      ),
    );
    await pumpApp(tester);

    await tester.tap(navLabel('Explore'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('explore-use-location')));
    await tester.pumpAndSettle();
    expect(find.text('Use your location?'), findsOneWidget);
    expect(
      find.textContaining('stays on this device and is never uploaded'),
      findsOneWidget,
    );

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(locationService.requestCalls, 1);
    expect(controller.currentLocation, isNotNull);
    expect(find.text('Location enabled'), findsOneWidget);
    expect(find.text('Nearest first'), findsOneWidget);

    final nearY = tester.getTopLeft(find.text('Near Booth')).dy;
    final farY = tester.getTopLeft(find.text('Far Booth')).dy;
    expect(nearY, lessThan(farY));
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile shows stats, dark theme toggle and safety links', (
    tester,
  ) async {
    configureView(tester);
    await prepare();
    await controller.addPlace(
      makePlace(name: 'Saved Booth', isSaved: true),
    );
    await controller.setThemeMode(ThemeMode.light);
    await pumpApp(tester);

    await tester.tap(navLabel('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Places added'), findsOneWidget);
    expect(find.text('Saved places'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Dark theme'), findsOneWidget);
    expect(find.text('Emergency information'), findsOneWidget);
    expect(find.text('Call 112'), findsOneWidget);
    expect(find.text('About your data'), findsOneWidget);
    expect(find.textContaining('no demo data'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Dark theme'))).brightness,
      Brightness.light,
    );

    await tapVisible(tester, find.byType(Switch));
    expect(controller.themeMode, ThemeMode.dark);
    expect(repository.settings['theme_mode'], 'dark');
    expect(
      Theme.of(tester.element(find.text('Dark theme'))).brightness,
      Brightness.dark,
    );

    await tapVisible(tester, find.byKey(const Key('profile-call-112')));
    expect(find.text('Call 112?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Call 112'),
      ),
    );
    await tester.pumpAndSettle();
    expect(launchService.launched.last.toString(), 'tel:112');
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact phone layout renders all main tabs without overflow', (
    tester,
  ) async {
    configureView(tester, size: const Size(360, 640));
    await prepare();
    await controller.addPlace(
      makePlace(
        name: 'Compact Test Booth',
        area: 'Small Area',
        latitude: 12.9716,
        longitude: 77.5946,
        isSaved: true,
      ),
    );
    await pumpApp(tester);
    expect(tester.takeException(), isNull);

    for (final label in ['Explore', 'Saved Places', 'Profile', 'Home']) {
      await tester.tap(navLabel(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
