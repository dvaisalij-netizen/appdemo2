import 'dart:convert';

import 'package:web/web.dart' as web;

import '../models/place.dart';
import 'place_repository.dart';

/// Browser localStorage repository used by the Chrome preview build.
///
/// Android builds use [AppDatabase] (SQLite) through `repository_factory_io.dart`.
/// Data stays on the device either way.
class WebPlaceRepository implements PlaceRepository {
  static const _placesKey = 'safemate.places.v1';
  static const _settingsKey = 'safemate.settings.v1';

  List<Map<String, Object?>> _readPlaces() {
    final raw = web.window.localStorage.getItem(_placesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, Object?>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  void _writePlaces(List<Map<String, Object?>> places) {
    web.window.localStorage.setItem(_placesKey, jsonEncode(places));
  }

  Map<String, String> _readSettings() {
    final raw = web.window.localStorage.getItem(_settingsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return decoded.map((key, value) => MapEntry('$key', '$value'));
    } catch (_) {
      return {};
    }
  }

  void _writeSettings(Map<String, String> settings) {
    web.window.localStorage.setItem(_settingsKey, jsonEncode(settings));
  }

  List<SafePlace> _sortedPlaces() {
    final places = _readPlaces().map(SafePlace.fromMap).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return places;
  }

  int _nextId(List<Map<String, Object?>> places) {
    var highest = 0;
    for (final place in places) {
      final id = place['id'];
      if (id is int && id > highest) highest = id;
    }
    return highest + 1;
  }

  @override
  Future<List<SafePlace>> getAllPlaces() async => _sortedPlaces();

  @override
  Future<int> insertPlace(SafePlace place) async {
    final places = _readPlaces();
    final id = place.id ?? _nextId(places);
    places.removeWhere((item) => item['id'] == id);
    final map = place.copyWith(id: id).toMap();
    map['id'] = id;
    places.add(map);
    _writePlaces(places);
    return id;
  }

  @override
  Future<void> updatePlace(SafePlace place) async {
    final places = _readPlaces();
    final index = places.indexWhere((item) => item['id'] == place.id);
    if (index < 0) throw StateError('Place not found');
    places[index] = place.toMap();
    _writePlaces(places);
  }

  @override
  Future<void> deletePlace(int id) async {
    final places = _readPlaces();
    places.removeWhere((item) => item['id'] == id);
    _writePlaces(places);
  }

  @override
  Future<void> setSaved(int id, bool isSaved) async {
    final places = _readPlaces();
    final index = places.indexWhere((item) => item['id'] == id);
    if (index < 0) throw StateError('Place not found');
    final updated = SafePlace.fromMap(places[index]).copyWith(
      isSaved: isSaved,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    places[index] = updated.toMap();
    _writePlaces(places);
  }

  @override
  Future<void> updateNotes(int id, String notes) async {
    final places = _readPlaces();
    final index = places.indexWhere((item) => item['id'] == id);
    if (index < 0) throw StateError('Place not found');
    final updated = SafePlace.fromMap(places[index]).copyWith(
      notes: notes,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    places[index] = updated.toMap();
    _writePlaces(places);
  }

  @override
  Future<bool> getOnboardingDone() async {
    return (await getSetting('onboarding_done')) == 'true';
  }

  @override
  Future<void> setOnboardingDone(bool done) {
    return setSetting('onboarding_done', done ? 'true' : 'false');
  }

  @override
  Future<String?> getSetting(String key) async => _readSettings()[key];

  @override
  Future<void> setSetting(String key, String value) async {
    final settings = _readSettings();
    settings[key] = value;
    _writeSettings(settings);
  }

  @override
  Future<void> close() async {}
}
