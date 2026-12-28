import 'package:flutter/material.dart';

import '../models/evacuation_models.dart';
import '../services/preferences_service.dart';

/// Root application state for EvacuationFlow.
class AppState extends ChangeNotifier {
  AppState({PreferencesService? preferencesService})
    : _preferences = preferencesService ?? PreferencesService();

  final PreferencesService _preferences;

  ThemeMode _themeMode = ThemeMode.light;
  String _languageCode = 'en';
  int _selectedTabIndex = 0;
  String? _selectedBuildingId;
  String? _selectedFloorId;
  bool _initialized = false;

  final List<Building> _buildings = [
    const Building(
      id: 'b-1',
      name: 'Central Engineering Block',
      category: 'College / Office',
      address: '120 Safety Avenue, Sector 4',
      floors: [
        BuildingFloor(
          id: 'f-1',
          name: 'Ground Floor',
          levelNumber: 0,
          markers: [
            SafetyMarker(
              id: 'm-1',
              type: SafetyMarkerType.emergencyExit,
              label: 'North Main Exit',
              xPercent: 0.18,
              yPercent: 0.22,
            ),
            SafetyMarker(
              id: 'm-2',
              type: SafetyMarkerType.staircase,
              label: 'East Stairwell',
              xPercent: 0.78,
              yPercent: 0.30,
            ),
            SafetyMarker(
              id: 'm-3',
              type: SafetyMarkerType.fireExtinguisher,
              label: 'Lobby CO2 Extinguisher',
              xPercent: 0.45,
              yPercent: 0.55,
            ),
            SafetyMarker(
              id: 'm-4',
              type: SafetyMarkerType.assemblyPoint,
              label: 'Courtyard Assembly A',
              xPercent: 0.50,
              yPercent: 0.85,
            ),
          ],
        ),
        BuildingFloor(
          id: 'f-2',
          name: 'First Floor',
          levelNumber: 1,
          markers: [
            SafetyMarker(
              id: 'm-5',
              type: SafetyMarkerType.staircase,
              label: 'East Stairwell',
              xPercent: 0.78,
              yPercent: 0.30,
            ),
            SafetyMarker(
              id: 'm-6',
              type: SafetyMarkerType.fireAlarm,
              label: 'Corridor Pull Station',
              xPercent: 0.32,
              yPercent: 0.48,
            ),
            SafetyMarker(
              id: 'm-7',
              type: SafetyMarkerType.firstAid,
              label: 'Lab First Aid Kit',
              xPercent: 0.62,
              yPercent: 0.65,
            ),
          ],
        ),
      ],
    ),
  ];

  final List<EvacuationPlan> _plans = [
    const EvacuationPlan(
      id: 'p-1',
      buildingId: 'b-1',
      buildingName: 'Central Engineering Block',
      emergencyType: EmergencyType.fire,
      primaryRoute: 'Main Corridor -> North Main Exit -> Courtyard Assembly A',
      alternativeRoute: 'East Stairwell -> South Service Gate -> Courtyard Assembly A',
      isApproved: true,
    ),
    const EvacuationPlan(
      id: 'p-2',
      buildingId: 'b-1',
      buildingName: 'Central Engineering Block',
      emergencyType: EmergencyType.earthquake,
      primaryRoute: 'Drop/Cover -> East Stairwell -> Open Courtyard Assembly A',
      alternativeRoute: 'Ground Corridor -> North Main Exit -> Open Lawn',
      isApproved: false,
    ),
  ];

  ThemeMode get themeMode => _themeMode;
  String get languageCode => _languageCode;
  int get selectedTabIndex => _selectedTabIndex;
  bool get initialized => _initialized;
  List<Building> get buildings => List.unmodifiable(_buildings);
  List<EvacuationPlan> get plans => List.unmodifiable(_plans);

  Building? get selectedBuilding {
    if (_buildings.isEmpty) return null;
    return _buildings.firstWhere(
      (b) => b.id == _selectedBuildingId,
      orElse: () => _buildings.first,
    );
  }

  BuildingFloor? get selectedFloor {
    final building = selectedBuilding;
    if (building == null || building.floors.isEmpty) return null;
    return building.floors.firstWhere(
      (f) => f.id == _selectedFloorId,
      orElse: () => building.floors.first,
    );
  }

  int get totalFloors =>
      _buildings.fold(0, (sum, b) => sum + b.floors.length);

  int get totalVerifiedExits =>
      _buildings.fold(0, (sum, b) => sum + b.verifiedExits);

  Future<void> initialize() async {
    _themeMode = await _preferences.loadThemeMode();
    if (_themeMode == ThemeMode.system) {
      _themeMode = ThemeMode.light;
    }
    _languageCode = await _preferences.loadLanguageCode();
    if (_buildings.isNotEmpty) {
      _selectedBuildingId = _buildings.first.id;
      if (_buildings.first.floors.isNotEmpty) {
        _selectedFloorId = _buildings.first.floors.first.id;
      }
    }
    _initialized = true;
    notifyListeners();
  }

  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void selectBuildingForMap(String buildingId, {String? floorId}) {
    _selectedBuildingId = buildingId;
    final building = _buildings.firstWhere(
      (b) => b.id == buildingId,
      orElse: () => _buildings.first,
    );
    if (floorId != null && building.floors.any((f) => f.id == floorId)) {
      _selectedFloorId = floorId;
    } else {
      _selectedFloorId =
          building.floors.isNotEmpty ? building.floors.first.id : null;
    }
    notifyListeners();
  }

  void selectFloorForMap(String floorId) {
    _selectedFloorId = floorId;
    notifyListeners();
  }

  void addBuilding({
    required String name,
    required String category,
    required String address,
  }) {
    final id = 'b-${DateTime.now().microsecondsSinceEpoch}';
    final floorId = 'f-${DateTime.now().microsecondsSinceEpoch}';
    _buildings.add(
      Building(
        id: id,
        name: name.trim(),
        category: category.trim(),
        address: address.trim(),
        floors: [
          BuildingFloor(id: floorId, name: 'Ground Floor', levelNumber: 0),
        ],
      ),
    );
    _selectedBuildingId ??= id;
    _selectedFloorId ??= floorId;
    notifyListeners();
  }

  void updateBuilding({
    required String id,
    required String name,
    required String category,
    required String address,
  }) {
    final idx = _buildings.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    _buildings[idx] = _buildings[idx].copyWith(
      name: name.trim(),
      category: category.trim(),
      address: address.trim(),
    );
    notifyListeners();
  }

  void deleteBuilding(String id) {
    _buildings.removeWhere((b) => b.id == id);
    _plans.removeWhere((p) => p.buildingId == id);
    if (_selectedBuildingId == id) {
      _selectedBuildingId = _buildings.isNotEmpty ? _buildings.first.id : null;
      _selectedFloorId = _buildings.isNotEmpty && _buildings.first.floors.isNotEmpty
          ? _buildings.first.floors.first.id
          : null;
    }
    notifyListeners();
  }

  void addFloor({
    required String buildingId,
    required String name,
    required int levelNumber,
  }) {
    final idx = _buildings.indexWhere((b) => b.id == buildingId);
    if (idx == -1) return;
    final floor = BuildingFloor(
      id: 'f-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      levelNumber: levelNumber,
    );
    final updatedFloors = [..._buildings[idx].floors, floor];
    _buildings[idx] = _buildings[idx].copyWith(floors: updatedFloors);
    notifyListeners();
  }

  void addMarker({
    required String buildingId,
    required String floorId,
    required SafetyMarkerType type,
    required String label,
    required double xPercent,
    required double yPercent,
  }) {
    final bIdx = _buildings.indexWhere((b) => b.id == buildingId);
    if (bIdx == -1) return;
    final fIdx = _buildings[bIdx].floors.indexWhere((f) => f.id == floorId);
    if (fIdx == -1) return;

    final marker = SafetyMarker(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      label: label.trim(),
      xPercent: xPercent.clamp(0.1, 0.9),
      yPercent: yPercent.clamp(0.1, 0.9),
    );
    final updatedFloors = [..._buildings[bIdx].floors];
    final targetFloor = updatedFloors[fIdx];
    updatedFloors[fIdx] = targetFloor.copyWith(
      markers: [...targetFloor.markers, marker],
    );
    _buildings[bIdx] = _buildings[bIdx].copyWith(floors: updatedFloors);
    notifyListeners();
  }

  void removeMarker({
    required String buildingId,
    required String floorId,
    required String markerId,
  }) {
    final bIdx = _buildings.indexWhere((b) => b.id == buildingId);
    if (bIdx == -1) return;
    final fIdx = _buildings[bIdx].floors.indexWhere((f) => f.id == floorId);
    if (fIdx == -1) return;

    final updatedFloors = [..._buildings[bIdx].floors];
    final targetFloor = updatedFloors[fIdx];
    updatedFloors[fIdx] = targetFloor.copyWith(
      markers: targetFloor.markers.where((m) => m.id != markerId).toList(),
    );
    _buildings[bIdx] = _buildings[bIdx].copyWith(floors: updatedFloors);
    notifyListeners();
  }

  void addPlan({
    required String buildingId,
    required EmergencyType emergencyType,
    required String primaryRoute,
    required String alternativeRoute,
  }) {
    final building = _buildings.firstWhere(
      (b) => b.id == buildingId,
      orElse: () => _buildings.first,
    );
    _plans.insert(
      0,
      EvacuationPlan(
        id: 'p-${DateTime.now().microsecondsSinceEpoch}',
        buildingId: building.id,
        buildingName: building.name,
        emergencyType: emergencyType,
        primaryRoute: primaryRoute.trim(),
        alternativeRoute: alternativeRoute.trim(),
        isApproved: false,
      ),
    );
    notifyListeners();
  }

  void togglePlanApproval(String planId) {
    final idx = _plans.indexWhere((p) => p.id == planId);
    if (idx == -1) return;
    _plans[idx] = _plans[idx].copyWith(isApproved: !_plans[idx].isApproved);
    notifyListeners();
  }

  void deletePlan(String planId) {
    _plans.removeWhere((p) => p.id == planId);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _preferences.saveThemeMode(mode);
  }

  Future<void> setLanguageCode(String code) async {
    if (_languageCode == code) return;
    _languageCode = code;
    notifyListeners();
    await _preferences.saveLanguageCode(code);
  }
}

/// Provides [AppState] to the widget tree.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
