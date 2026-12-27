import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../models/sample_cities.dart';
import '../services/backend.dart';
import '../services/local_backend.dart';

class AppController extends ChangeNotifier {
  AppController({
    required SharedPreferences prefs,
    required bool firebaseReady,
  })  : _prefs = prefs,
        _firebaseReady = firebaseReady;

  final SharedPreferences _prefs;
  final bool _firebaseReady;
  late final AppBackend backend;

  bool _initializing = true;
  bool get initializing => _initializing;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  String _languageCode = 'en';
  String get languageCode => _languageCode;

  bool _onboardingDone = false;
  bool get onboardingDone => _onboardingDone;

  bool _signedIn = false;
  bool get isSignedIn => _signedIn;

  String _uid = '';
  String get uid => _uid;

  String _userName = '';
  String get userName => _userName;

  String _userEmail = '';
  String get userEmail => _userEmail;

  UserData data = UserData();

  String? lastCloudError;
  bool _disposed = false;
  bool _loadingAccount = false;
  bool get loadingAccount => _loadingAccount;
  StreamSubscription<BackendAccount?>? _authSub;
  Timer? _persistTimer;

  bool get isCloud => _firebaseReady && backend.isCloud;

  static const _themeKey = 'costflow_theme_mode_v1';
  static const _languageKey = 'costflow_language_v1';
  static const _onboardingKey = 'costflow_onboarding_done_v1';

  Future<void> initialize() async {
    _themeMode = _prefs.getString(_themeKey) == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;
    _languageCode =
        _prefs.getString(_languageKey) == 'ta' ? 'ta' : 'en';
    _onboardingDone = _prefs.getBool(_onboardingKey) ?? false;

    backend = _firebaseReady ? FirebaseBackend() : LocalBackend(_prefs);
    await backend.init();
    _authSub = backend.authStateChanges.listen((account) {
      final currentUid = account?.uid ?? '';
      if (currentUid != _uid || (account == null && _signedIn)) {
        unawaited(_applyAccount(account));
      }
    });
    await _applyAccount(backend.currentAccount);
    _initializing = false;
    _notify();
  }

  Future<void> _applyAccount(BackendAccount? account) async {
    if (account == null) {
      _signedIn = false;
      _uid = '';
      _userName = '';
      _userEmail = '';
      data = UserData();
      _loadingAccount = false;
      _notify();
      return;
    }
    _uid = account.uid;
    _userEmail = account.email ?? '';
    _loadingAccount = true;
    _notify();
    Map<String, dynamic>? raw;
    try {
      raw = await backend.loadUserData(account.uid);
      lastCloudError = null;
    } catch (e) {
      lastCloudError = e.toString();
    }
    // The account may have changed while loading.
    final current = backend.currentAccount;
    if (current == null || current.uid != _uid) return;
    data = UserData.fromMap(raw);
    final storedName = account.name;
    _userName = (storedName != null && storedName.trim().isNotEmpty)
        ? storedName.trim()
        : (_userEmail.isNotEmpty
            ? _userEmail.split('@').first
            : 'User');
    _signedIn = true;
    _loadingAccount = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _schedulePersist() {
    if (_uid.isEmpty) return;
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 450), () {
      unawaited(_persistNow());
    });
  }

  Future<void> _persistNow() async {
    if (_uid.isEmpty) return;
    try {
      await backend.saveUserData(_uid, data.toMap());
      if (lastCloudError != null) {
        lastCloudError = null;
        _notify();
      }
    } catch (e) {
      lastCloudError = e.toString();
      _notify();
    }
  }

  Future<void> flushPersist() async {
    _persistTimer?.cancel();
    await _persistNow();
  }

  // ---------------------------------------------------------------- Auth
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await backend.signUp(name: name, email: email, password: password);
    await _applyAccount(backend.currentAccount);
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await backend.signIn(email: email, password: password);
    await _applyAccount(backend.currentAccount);
  }

  Future<void> signOut() async {
    await flushPersist();
    await backend.signOut();
    _signedIn = false;
    _uid = '';
    _userName = '';
    _userEmail = '';
    data = UserData();
    _notify();
  }

  Future<void> sendPasswordReset(String email) =>
      backend.sendPasswordReset(email);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      backend.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

  Future<void> updateProfileName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await backend.updateDisplayName(trimmed);
    _userName = trimmed;
    _notify();
    await _persistNow();
  }

  Future<void> setAvatarIndex(int index) async {
    data.avatarIndex = index;
    _notify();
    _schedulePersist();
  }

  Future<void> deleteAccount() async {
    _persistTimer?.cancel();
    if (_uid.isNotEmpty) {
      try {
        await backend.deleteUserData(_uid);
      } catch (_) {
        // Account deletion below is the source of truth.
      }
    }
    await backend.deleteAccount();
    _signedIn = false;
    _uid = '';
    _userName = '';
    _userEmail = '';
    data = UserData();
    _notify();
  }

  Future<void> clearAllData() async {
    _persistTimer?.cancel();
    data = UserData();
    _notify();
    await _persistNow();
  }

  // ------------------------------------------------------------ Preferences
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString(_themeKey, mode == ThemeMode.dark ? 'dark' : 'light');
    _notify();
  }

  Future<void> toggleDarkMode(bool dark) =>
      setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);

  Future<void> setLanguage(String code) async {
    _languageCode = code == 'ta' ? 'ta' : 'en';
    await _prefs.setString(_languageKey, _languageCode);
    _notify();
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    await _prefs.setBool(_onboardingKey, true);
    _notify();
  }

  // ------------------------------------------------------------ Salary/Offers
  void updateSalary(SalaryProfile profile) {
    data.salary = profile;
    _notify();
    _schedulePersist();
  }

  void upsertOffer(JobOffer offer) {
    final index = data.offers.indexWhere((o) => o.id == offer.id);
    if (index >= 0) {
      data.offers[index] = offer;
    } else {
      data.offers.add(offer);
    }
    _notify();
    _schedulePersist();
  }

  void deleteOffer(String id) {
    data.offers.removeWhere((o) => o.id == id);
    _notify();
    _schedulePersist();
  }

  // ----------------------------------------------------------------- Cities
  void upsertCity(CityProfile city) {
    final index = data.cities.indexWhere((c) => c.id == city.id);
    if (index >= 0) {
      data.cities[index] = city;
    } else {
      data.cities.add(city);
    }
    _notify();
    _schedulePersist();
  }

  void deleteCity(String id) {
    data.cities.removeWhere((c) => c.id == id);
    _notify();
    _schedulePersist();
  }

  int addTemplateCities(List<CityTemplate> templates) {
    var added = 0;
    final existingNames =
        data.cities.map((c) => c.name.trim().toLowerCase()).toSet();
    for (final template in templates) {
      if (existingNames.contains(template.name.trim().toLowerCase())) {
        continue;
      }
      data.cities.add(
        CityProfile(
          id: _newId('city'),
          name: template.name,
          expenses: template.expenseMap,
          createdAt: DateTime.now(),
          isSample: true,
        ),
      );
      existingNames.add(template.name.trim().toLowerCase());
      added++;
    }
    if (added > 0) {
      _notify();
      _schedulePersist();
    }
    return added;
  }

  // -------------------------------------------------------------- Comparisons
  ComparisonRecord calculateComparison({
    required List<CityProfile> cities,
    required double monthlyTakeHome,
    required String salarySourceLabel,
  }) {
    final snapshots = cities.map((city) {
      final expenses = city.totalExpenses;
      final savings = monthlyTakeHome - expenses;
      final percent = monthlyTakeHome > 0
          ? savings / monthlyTakeHome * 100
          : 0.0;
      return CityComparisonSnapshot(
        cityId: city.id,
        cityName: city.name,
        totalExpenses: expenses,
        savingsMonthly: savings,
        savingsPercent: percent,
        expenses: city.normalizedExpenses,
      );
    }).toList()
      ..sort((a, b) => b.savingsMonthly.compareTo(a.savingsMonthly));

    return ComparisonRecord(
      id: _newId('cmp'),
      createdAt: DateTime.now(),
      salarySourceLabel: salarySourceLabel,
      monthlyTakeHome: monthlyTakeHome,
      cities: snapshots,
    );
  }

  void addHistory(ComparisonRecord record) {
    data.history.insert(0, record);
    if (data.history.length > 50) {
      data.history.removeRange(50, data.history.length);
    }
    _notify();
    _schedulePersist();
  }

  void deleteHistory(String id) {
    data.history.removeWhere((h) => h.id == id);
    _notify();
    _schedulePersist();
  }

  void clearHistory() {
    data.history.clear();
    _notify();
    _schedulePersist();
  }

  String _newId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${(data.cities.length + data.offers.length + data.history.length)}';

  @override
  void dispose() {
    _disposed = true;
    _persistTimer?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}

class AppControllerScope extends InheritedNotifier<AppController> {
  const AppControllerScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppControllerScope>();
    assert(scope != null, 'AppControllerScope not found in context');
    return scope!.notifier!;
  }

  static AppController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppControllerScope>()
        ?.notifier;
  }
}
