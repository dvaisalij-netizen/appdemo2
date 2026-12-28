import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:evacuation_flow/core/constants/app_constants.dart';
import 'package:evacuation_flow/main.dart';
import 'package:evacuation_flow/state/app_state.dart';

void main() {
  testWidgets('All navigation tabs open distinct screens and disclaimer stays on Dashboard', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialize();

    await tester.pumpWidget(EvacuationFlowApp(state: state));
    await tester.pumpAndSettle();

    // Dashboard is active and shows the disclaimer banner in its intended spot.
    expect(find.byKey(const Key('dashboard_screen')), findsOneWidget);
    expect(find.text(AppConstants.tagline), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('safety_disclaimer_banner')),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('dashboard_screen')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.byKey(const Key('safety_disclaimer_banner')), findsOneWidget);

    // Scroll back up to tap Quick Action button.
    await tester.scrollUntilVisible(
      find.text('Manage Buildings'),
      -200,
      scrollable: find.descendant(
        of: find.byKey(const Key('dashboard_screen')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('Manage Buildings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buildings_screen')), findsOneWidget);
    expect(find.text('Central Engineering Block'), findsOneWidget);

    // Open BuildingDetailScreen by tapping the building card.
    await tester.tap(find.text('Central Engineering Block'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('building_detail_screen')), findsOneWidget);
    expect(find.text('Ground Floor'), findsOneWidget);

    // Navigate back to BuildingsScreen.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buildings_screen')), findsOneWidget);

    // Add a new building via FAB.
    await tester.tap(find.byKey(const Key('add_building_fab')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('building_name_field')),
      'North Science Wing',
    );
    await tester.tap(find.byKey(const Key('save_building_button')));
    await tester.pumpAndSettle();
    expect(find.text('North Science Wing'), findsOneWidget);

    // Navigate to Floor Map tab.
    await tester.tap(find.text('Floor Map'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floor_map_screen')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('North Main Exit'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('floor_map_screen')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('North Main Exit'), findsOneWidget);

    // Navigate to Plans tab.
    await tester.tap(find.text('Plans'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plans_screen')), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Earthquake'));
    await tester.pumpAndSettle();
    expect(find.text('Pending Review'), findsOneWidget);

    // Navigate to Settings tab and toggle Dark Theme.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings_screen')), findsOneWidget);
    await tester.tap(find.text('Dark Theme'));
    await tester.pumpAndSettle();
    expect(state.themeMode, ThemeMode.dark);
  });
}
