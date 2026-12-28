import 'package:safemate/data/place_repository.dart';
import 'package:safemate/models/place.dart';
import 'package:safemate/services/launch_service.dart';
import 'package:safemate/services/location_service.dart';

class MemoryPlaceRepository implements PlaceRepository {
  final List<SafePlace> places = [];
  final Map<String, String> settings = {};
  int _nextId = 1;

  void _sort() {
    places.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<List<SafePlace>> getAllPlaces() async {
    _sort();
    return List<SafePlace>.from(places);
  }

  @override
  Future<int> insertPlace(SafePlace place) async {
    final id = place.id ?? _nextId++;
    if (id >= _nextId) _nextId = id + 1;
    places.removeWhere((item) => item.id == id);
    places.add(place.copyWith(id: id));
    _sort();
    return id;
  }

  @override
  Future<void> updatePlace(SafePlace place) async {
    final index = places.indexWhere((item) => item.id == place.id);
    if (index < 0) throw StateError('Place not found');
    places[index] = place;
    _sort();
  }

  @override
  Future<void> deletePlace(int id) async {
    places.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> setSaved(int id, bool isSaved) async {
    final index = places.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('Place not found');
    places[index] = places[index].copyWith(
      isSaved: isSaved,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _sort();
  }

  @override
  Future<void> updateNotes(int id, String notes) async {
    final index = places.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('Place not found');
    places[index] = places[index].copyWith(
      notes: notes,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _sort();
  }

  @override
  Future<bool> getOnboardingDone() async {
    return settings['onboarding_done'] == 'true';
  }

  @override
  Future<void> setOnboardingDone(bool done) async {
    settings['onboarding_done'] = done ? 'true' : 'false';
  }

  @override
  Future<String?> getSetting(String key) async => settings[key];

  @override
  Future<void> setSetting(String key, String value) async {
    settings[key] = value;
  }

  @override
  Future<void> close() async {}
}

class FakeLocationService implements LocationService {
  bool serviceEnabled = true;
  LocationPermissionState permission = LocationPermissionState.granted;
  LocationPermissionState requestResult = LocationPermissionState.granted;
  GeoPoint position = const GeoPoint(latitude: 12.9716, longitude: 77.5946);
  bool throwOnPosition = false;
  int requestCalls = 0;
  int positionCalls = 0;

  @override
  Future<bool> isServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermissionState> checkPermission() async => permission;

  @override
  Future<LocationPermissionState> requestPermission() async {
    requestCalls++;
    permission = requestResult;
    return permission;
  }

  @override
  Future<GeoPoint> getCurrentPosition() async {
    positionCalls++;
    if (throwOnPosition) throw StateError('location unavailable');
    return position;
  }

  @override
  Future<bool> openAppSettings() async => true;
}

class FakeLaunchService implements LaunchService {
  final List<Uri> launched = [];
  bool result = true;
  bool Function(Uri uri)? handler;

  @override
  Future<bool> launch(Uri uri) async {
    launched.add(uri);
    return handler?.call(uri) ?? result;
  }
}

SafePlace makePlace({
  int? id,
  String name = 'Central Police Booth',
  String area = 'MG Road',
  String address = '12 Main Street',
  PlaceCategory category = PlaceCategory.policeBooth,
  String openingHours = 'Open 24 hours',
  String notes = '',
  double? latitude,
  double? longitude,
  bool isSaved = false,
  int? updatedAt,
}) {
  final timestamp = updatedAt ?? DateTime.now().millisecondsSinceEpoch;
  return SafePlace(
    id: id,
    name: name,
    area: area,
    address: address,
    category: category,
    openingHours: openingHours,
    notes: notes,
    latitude: latitude,
    longitude: longitude,
    isSaved: isSaved,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
}
