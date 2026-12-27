import 'package:costflow/main.dart';
import 'package:costflow/models/models.dart';
import 'package:costflow/models/sample_cities.dart';
import 'package:costflow/services/backend.dart';
import 'package:costflow/state/app_controller.dart';
import 'package:costflow/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('salary take-home and offer calculations are automatic', () {
    const salary = SalaryProfile(
      monthlyGross: 60000,
      taxPercent: 10,
      pfPercent: 12,
      otherMonthlyDeductions: 200,
    );
    expect(salary.monthlyTax, 6000);
    expect(salary.monthlyPf, 7200);
    expect(salary.monthlyTakeHome, closeTo(46600, 0.001));
    expect(salary.annualTakeHome, closeTo(559200, 0.001));

    final offer = JobOffer(
      id: 'offer_1',
      company: 'Acme',
      role: 'Engineer',
      monthlySalary: 90000,
      createdAt: DateTime(2026, 1, 1),
    );
    expect(offer.monthlyTakeHome(salary), closeTo(90000 - 9000 - 10800 - 200, 0.001));
    expect(
      offer.annualTakeHome(salary),
      closeTo((90000 - 9000 - 10800 - 200) * 12, 0.001),
    );
  });

  test('sample city templates cover Indian cities as estimates', () {
    final names = kSampleCityTemplates.map((t) => t.name).toList();
    expect(names, containsAll(['Bangalore', 'Chennai', 'Coimbatore']));
    for (final template in kSampleCityTemplates) {
      expect(template.expenseMap.length, ExpenseCategory.values.length);
      expect(template.total, greaterThan(0));
    }
  });

  test('offline backend supports auth, cities, comparison and history', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppController(prefs: prefs, firebaseReady: false);
    addTearDown(controller.dispose);

    await controller.initialize();
    expect(controller.initializing, isFalse);
    expect(controller.isSignedIn, isFalse);
    expect(controller.isCloud, isFalse);

    await controller.completeOnboarding();
    expect(controller.onboardingDone, isTrue);

    await controller.signUp(
      name: 'Asha',
      email: 'Asha@Example.com',
      password: 'secret1',
    );
    expect(controller.isSignedIn, isTrue);
    expect(controller.userName, 'Asha');
    expect(controller.userEmail, 'asha@example.com');
    expect(controller.data.cities, isEmpty);

    final added = controller.addTemplateCities(kSampleCityTemplates);
    expect(added, kSampleCityTemplates.length);
    expect(controller.addTemplateCities(kSampleCityTemplates), 0);
    expect(controller.data.cities.length, kSampleCityTemplates.length);

    controller.upsertOffer(
      JobOffer(
        id: 'o1',
        company: 'Acme',
        role: 'Engineer',
        monthlySalary: 90000,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    expect(controller.data.offers.length, 1);

    final record = controller.calculateComparison(
      cities: controller.data.cities,
      monthlyTakeHome: 62000,
      salarySourceLabel: 'Current salary',
    );
    expect(record.cities.length, controller.data.cities.length);
    for (var i = 1; i < record.cities.length; i++) {
      expect(
        record.cities[i - 1].savingsMonthly,
        greaterThanOrEqualTo(record.cities[i].savingsMonthly),
      );
    }
    expect(record.bestCity, isNotNull);
    final best = record.bestCity!;
    expect(best.savingsMonthly, closeTo(62000 - best.totalExpenses, 0.001));
    expect(
      best.savingsPercent,
      closeTo(best.savingsMonthly / 62000 * 100, 0.001),
    );

    controller.addHistory(record);
    expect(controller.data.history.length, 1);

    await controller.toggleDarkMode(true);
    await controller.setLanguage('ta');
    expect(controller.themeMode, ThemeMode.dark);
    expect(controller.languageCode, 'ta');
    await controller.setLanguage('en');
    await controller.toggleDarkMode(false);

    await controller.changePassword(
      currentPassword: 'secret1',
      newPassword: 'secret2',
    );
    await controller.flushPersist();
    await controller.signOut();
    expect(controller.isSignedIn, isFalse);

    await expectLater(
      controller.signIn(email: 'asha@example.com', password: 'secret1'),
      throwsA(isA<UserFacingException>()),
    );
    await controller.signIn(email: 'asha@example.com', password: 'secret2');
    expect(controller.isSignedIn, isTrue);
    expect(controller.data.cities.length, kSampleCityTemplates.length);
    expect(controller.data.offers.length, 1);
    expect(controller.data.history.length, 1);

    await controller.updateProfileName('Asha Rao');
    expect(controller.userName, 'Asha Rao');
    await controller.setAvatarIndex(2);
    expect(controller.data.avatarIndex, 2);

    await controller.flushPersist();
    await controller.deleteAccount();
    expect(controller.isSignedIn, isFalse);
  });

  testWidgets('dashboard, tabs and theme render for a signed-in user',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1500);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'costflow_onboarding_done_v1': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final controller = AppController(prefs: prefs, firebaseReady: false);
    addTearDown(controller.dispose);
    await controller.initialize();
    await controller.signUp(
      name: 'Asha',
      email: 'asha@example.com',
      password: 'secret1',
    );
    controller.addTemplateCities(kSampleCityTemplates.take(2).toList());
    await controller.flushPersist();

    await tester.pumpWidget(CostFlowApp(controller: controller, skipSplash: true));
    await tester.pumpAndSettle();

    Finder navLabel(String label) => find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        );

    expect(find.text('Hello, Asha'), findsOneWidget);
    expect(find.text('Monthly take-home'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(navLabel('Home'), findsOneWidget);
    expect(navLabel('Cities'), findsOneWidget);
    expect(navLabel('Compare'), findsOneWidget);
    expect(navLabel('Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(navLabel('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Preferences'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Preferences'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Tamil'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Tamil'), findsOneWidget);
    await tester.tap(find.text('Tamil'));
    await tester.pumpAndSettle();
    expect(controller.languageCode, 'ta');

    await tester.scrollUntilVisible(find.text('English'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(controller.languageCode, 'en');

    await tester.scrollUntilVisible(find.byType(Switch), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(controller.isDarkMode, isTrue);
    expect(AppTheme.dark().brightness, Brightness.dark);

    await tester.tap(navLabel('Cities'));
    await tester.pumpAndSettle();
    expect(find.text('Add City'), findsWidgets);

    await tester.tap(navLabel('Compare'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
