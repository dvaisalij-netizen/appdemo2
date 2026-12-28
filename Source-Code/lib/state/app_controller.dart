import 'package:material_ui/material_ui.dart';

import '../data/place_repository.dart';
import '../models/place.dart';
import '../services/launch_service.dart';
import '../services/location_service.dart';
import '../utils/distance.dart';

enum LocationStatus {
  idle,
  requesting,
  available,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

class AppController extends ChangeNotifier {
  AppController({
    required this.repository,
    required this.locationService,
    required this.launchService,
  });

  final PlaceRepository repository;
  final LocationService locationService;
  final LaunchService launchService;

  List<SafePlace> _places = [];
  bool _loading = true;
  bool _initialized = false;
  bool _onboardingDone = false;
  String? _initialError;
  String? _actionError;
  ThemeMode _themeMode = ThemeMode.system;
  GeoPoint? _currentLocation;
  LocationStatus _locationStatus = LocationStatus.idle;
  String _searchQuery = '';
  PlaceCategory? _categoryFilter;

  List<SafePlace> get places => List.unmodifiable(_places);
  bool get loading => _loading;
  bool get initialized => _initialized;
  bool get onboardingDone => _onboardingDone;
  String? get initialError => _initialError;
  String? get actionError => _actionError;
  ThemeMode get themeMode => _themeMode;
  GeoPoint? get currentLocation => _currentLocation;
  LocationStatus get locationStatus => _locationStatus;
  String get searchQuery => _searchQuery;
  PlaceCategory? get categoryFilter => _categoryFilter;

  int get savedCount => _places.where((p) => p.isSaved).length;

  Future<void> initialize() async {
    _loading = true;
    _initialError = null;
    notifyListeners();
    try {
      _onboardingDone = await repository.getOnboardingDone();
      final storedTheme = await repository.getSetting('theme_mode');
      _themeMode = _parseThemeMode(storedTheme);
      await _reloadPlaces();
      _initialized = true;
    } catch (_) {
      _initialError = 'Could not load your saved data. Please try again.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _themeModeValue(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> _reloadPlaces() async {
    _places = await repository.getAllPlaces();
  }

  Future<void> completeOnboarding() async {
    try {
      await repository.setOnboardingDone(true);
      _onboardingDone = true;
    } catch (_) {
      _actionError = 'Could not save onboarding preference.';
    }
    notifyListeners();
  }

  Future<bool> addPlace(SafePlace place) async {
    _actionError = null;
    try {
      await repository.insertPlace(place);
      await _reloadPlaces();
      notifyListeners();
      return true;
    } catch (_) {
      _actionError = 'Could not save this place. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePlace(SafePlace place) async {
    _actionError = null;
    if (place.id == null) {
      _actionError = 'This place could not be found.';
      notifyListeners();
      return false;
    }
    try {
      await repository.updatePlace(place);
      await _reloadPlaces();
      notifyListeners();
      return true;
    } catch (_) {
      _actionError = 'Could not update this place. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePlace(int id) async {
    _actionError = null;
    try {
      await repository.deletePlace(id);
      await _reloadPlaces();
      notifyListeners();
      return true;
    } catch (_) {
      _actionError = 'Could not delete this place. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleSaved(SafePlace place) async {
    final id = place.id;
    if (id == null) return false;
    _actionError = null;
    try {
      await repository.setSaved(id, !place.isSaved);
      await _reloadPlaces();
      notifyListeners();
      return true;
    } catch (_) {
      _actionError = 'Could not update saved places. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateNotes(int id, String notes) async {
    _actionError = null;
    try {
      await repository.updateNotes(id, notes.trim());
      await _reloadPlaces();
      notifyListeners();
      return true;
    } catch (_) {
      _actionError = 'Could not save your note. Please try again.';
      notifyListeners();
      return false;
    }
  }

  SafePlace? placeById(int? id) {
    if (id == null) return null;
    for (final place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      await repository.setSetting('theme_mode', _themeModeValue(mode));
    } catch (_) {
      _actionError = 'Could not save theme preference.';
      notifyListeners();
    }
  }

  void updateSearch(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(PlaceCategory? category) {
    if (_categoryFilter == category) return;
    _categoryFilter = category;
    notifyListeners();
  }

  void clearFilters() {
    if (_searchQuery.isEmpty && _categoryFilter == null) return;
    _searchQuery = '';
    _categoryFilter = null;
    notifyListeners();
  }

  double? distanceKmFor(SafePlace place) {
    final location = _currentLocation;
    if (location == null || !place.hasCoordinates) return null;
    return distanceKmBetween(
      location.latitude,
      location.longitude,
      place.latitude!,
      place.longitude!,
    );
  }

  List<SafePlace> filteredPlaces({
    String? queryOverride,
    PlaceCategory? category,
    bool useActiveCategory = true,
    bool savedOnly = false,
    bool sortByDistance = false,
  }) {
    final query = (queryOverride ?? _searchQuery).trim().toLowerCase();
    final activeCategory = useActiveCategory
        ? (category ?? _categoryFilter)
        : category;
    final filtered = _places.where((place) {
      if (savedOnly && !place.isSaved) return false;
      if (activeCategory != null && place.category != activeCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return place.name.toLowerCase().contains(query) ||
          place.area.toLowerCase().contains(query) ||
          place.address.toLowerCase().contains(query) ||
          place.category.label.toLowerCase().contains(query) ||
          place.openingHours.toLowerCase().contains(query);
    }).toList();

    if (sortByDistance && _currentLocation != null) {
      filtered.sort((a, b) {
        final distanceA = distanceKmFor(a);
        final distanceB = distanceKmFor(b);
        if (distanceA == null && distanceB == null) {
          return b.updatedAt.compareTo(a.updatedAt);
        }
        if (distanceA == null) return 1;
        if (distanceB == null) return -1;
        return distanceA.compareTo(distanceB);
      });
    } else {
      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return filtered;
  }

  Future<LocationStatus> enableLocation() async {
    _locationStatus = LocationStatus.requesting;
    notifyListeners();
    try {
      final serviceEnabled = await locationService.isServiceEnabled();
      if (!serviceEnabled) {
        _locationStatus = LocationStatus.serviceDisabled;
        notifyListeners();
        return _locationStatus;
      }

      var permission = await locationService.checkPermission();
      if (permission == LocationPermissionState.denied) {
        permission = await locationService.requestPermission();
      }
      if (permission == LocationPermissionState.deniedForever) {
        _locationStatus = LocationStatus.permissionDeniedForever;
        notifyListeners();
        return _locationStatus;
      }
      if (permission != LocationPermissionState.granted) {
        _locationStatus = LocationStatus.permissionDenied;
        notifyListeners();
        return _locationStatus;
      }

      final position = await locationService.getCurrentPosition();
      _currentLocation = position;
      _locationStatus = LocationStatus.available;
      notifyListeners();
      return _locationStatus;
    } catch (_) {
      _locationStatus = LocationStatus.error;
      notifyListeners();
      return _locationStatus;
    }
  }

  void clearLocation() {
    _currentLocation = null;
    _locationStatus = LocationStatus.idle;
    notifyListeners();
  }

  Future<bool> openAppSettings() => locationService.openAppSettings();

  Future<bool> callNumber(String number) async {
    final cleaned = number.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) return false;
    return launchService.launch(Uri(scheme: 'tel', path: cleaned));
  }

  Future<bool> openMapFor(SafePlace place) async {
    if (!place.hasCoordinates) return false;
    final lat = place.latitude!;
    final lng = place.longitude!;
    final label = Uri.encodeComponent(place.name);
    final geoUri = Uri.parse('geo:$lat,$lng?q=$lat,$lng($label)');
    var launched = await launchService.launch(geoUri);
    if (launched) return true;
    final webUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    launched = await launchService.launch(webUri);
    return launched;
  }
}

class AppControllerScope extends InheritedNotifier<AppController> {
  const AppControllerScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppControllerScope>();
    assert(scope != null, 'AppControllerScope not found in widget tree');
    return scope!.notifier!;
  }
}
