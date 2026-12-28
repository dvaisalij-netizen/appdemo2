import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safemate/models/place.dart';
import 'package:safemate/state/app_controller.dart';

import 'test_helpers.dart';

void main() {
  late MemoryPlaceRepository repository;
  late FakeLocationService locationService;
  late FakeLaunchService launchService;
  late AppController controller;

  setUp(() async {
    repository = MemoryPlaceRepository();
    locationService = FakeLocationService();
    launchService = FakeLaunchService();
    controller = AppController(
      repository: repository,
      locationService: locationService,
      launchService: launchService,
    );
    await controller.initialize();
  });

  tearDown(() {
    controller.dispose();
  });

  test('starts empty and supports onboarding and CRUD persistence', () async {
    expect(controller.initialized, isTrue);
    expect(controller.onboardingDone, isFalse);
    expect(controller.places, isEmpty);

    await controller.completeOnboarding();
    expect(controller.onboardingDone, isTrue);
    expect(await repository.getOnboardingDone(), isTrue);

    final added = makePlace(
      name: 'Metro Help Desk',
      area: 'Indiranagar',
      address: '100 Feet Road',
      category: PlaceCategory.helpDesk,
      openingHours: '9 AM to 6 PM',
      notes: 'Near the ticket counter',
      latitude: 12.9784,
      longitude: 77.6408,
    );
    expect(await controller.addPlace(added), isTrue);
    expect(controller.places, hasLength(1));
    final savedPlace = controller.places.single;
    expect(savedPlace.id, isNotNull);
    expect(savedPlace.name, 'Metro Help Desk');

    expect(
      controller.filteredPlaces(queryOverride: 'indiranagar'),
      hasLength(1),
    );
    expect(controller.filteredPlaces(queryOverride: '100 feet'), hasLength(1));
    expect(
      controller.filteredPlaces(
        queryOverride: '',
        category: PlaceCategory.wellLitPublicPlace,
      ),
      isEmpty,
    );

    expect(await controller.toggleSaved(savedPlace), isTrue);
    expect(controller.savedCount, 1);
    expect(controller.placeById(savedPlace.id)!.isSaved, isTrue);

    expect(
      await controller.updateNotes(savedPlace.id!, 'Well lit entrance'),
      isTrue,
    );
    expect(controller.placeById(savedPlace.id)!.notes, 'Well lit entrance');

    final edited = controller
        .placeById(savedPlace.id)!
        .copyWith(name: 'Metro Station Help Desk', updatedAt: 2000);
    expect(await controller.updatePlace(edited), isTrue);
    expect(
      controller.placeById(savedPlace.id)!.name,
      'Metro Station Help Desk',
    );

    expect(await controller.deletePlace(savedPlace.id!), isTrue);
    expect(controller.places, isEmpty);
  });

  test('search, category filter and theme preference are stored', () async {
    await controller.addPlace(
      makePlace(name: 'Lake Police Booth', area: 'Ulsoor'),
    );
    await controller.addPlace(
      makePlace(
        name: 'Bright Park',
        area: 'Cubbon Park',
        category: PlaceCategory.wellLitPublicPlace,
        updatedAt: 3000,
      ),
    );
    await controller.completeOnboarding();

    controller.updateSearch('cubbon');
    expect(controller.filteredPlaces(), hasLength(1));
    expect(controller.filteredPlaces().single.name, 'Bright Park');

    controller.setCategoryFilter(PlaceCategory.policeBooth);
    expect(controller.filteredPlaces(queryOverride: ''), hasLength(1));
    expect(
      controller.filteredPlaces(queryOverride: '').single.name,
      'Lake Police Booth',
    );

    controller.clearFilters();
    expect(controller.searchQuery, isEmpty);
    expect(controller.categoryFilter, isNull);

    await controller.setThemeMode(ThemeMode.dark);
    expect(controller.themeMode, ThemeMode.dark);
    expect(repository.settings['theme_mode'], 'dark');

    final nextController = AppController(
      repository: repository,
      locationService: locationService,
      launchService: launchService,
    );
    addTearDown(nextController.dispose);
    await nextController.initialize();
    expect(nextController.onboardingDone, isTrue);
    expect(nextController.themeMode, ThemeMode.dark);
    expect(nextController.places, hasLength(2));
  });
}
