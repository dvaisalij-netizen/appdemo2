import 'package:flutter/material.dart';

enum SafetyMarkerType {
  emergencyExit('Emergency Exit', Icons.exit_to_app, Color(0xFF2E7D32)),
  staircase('Staircase', Icons.stairs, Color(0xFF1565C0)),
  fireExtinguisher('Fire Extinguisher', Icons.fire_extinguisher, Color(0xFFD32F2F)),
  firstAid('First Aid Kit', Icons.medical_services, Color(0xFF00897B)),
  fireAlarm('Fire Alarm', Icons.notifications_active, Color(0xFFEF6C00)),
  assemblyPoint('Assembly Point', Icons.groups, Color(0xFF6A1B9A));

  const SafetyMarkerType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum EmergencyType {
  fire('Fire'),
  earthquake('Earthquake'),
  gasLeak('Gas Leak');

  const EmergencyType(this.label);

  final String label;
}

class SafetyMarker {
  const SafetyMarker({
    required this.id,
    required this.type,
    required this.label,
    required this.xPercent,
    required this.yPercent,
    this.isVerified = true,
  });

  final String id;
  final SafetyMarkerType type;
  final String label;
  final double xPercent;
  final double yPercent;
  final bool isVerified;
}

class BuildingFloor {
  const BuildingFloor({
    required this.id,
    required this.name,
    required this.levelNumber,
    this.markers = const [],
  });

  final String id;
  final String name;
  final int levelNumber;
  final List<SafetyMarker> markers;

  BuildingFloor copyWith({
    String? id,
    String? name,
    int? levelNumber,
    List<SafetyMarker>? markers,
  }) {
    return BuildingFloor(
      id: id ?? this.id,
      name: name ?? this.name,
      levelNumber: levelNumber ?? this.levelNumber,
      markers: markers ?? this.markers,
    );
  }
}

class Building {
  const Building({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    this.floors = const [],
  });

  final String id;
  final String name;
  final String category;
  final String address;
  final List<BuildingFloor> floors;

  int get totalMarkers =>
      floors.fold(0, (sum, floor) => sum + floor.markers.length);

  int get verifiedExits => floors.fold(
    0,
    (sum, floor) =>
        sum +
        floor.markers
            .where((m) => m.type == SafetyMarkerType.emergencyExit && m.isVerified)
            .length,
  );

  Building copyWith({
    String? id,
    String? name,
    String? category,
    String? address,
    List<BuildingFloor>? floors,
  }) {
    return Building(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      address: address ?? this.address,
      floors: floors ?? this.floors,
    );
  }
}

class EvacuationPlan {
  const EvacuationPlan({
    required this.id,
    required this.buildingId,
    required this.buildingName,
    required this.emergencyType,
    required this.primaryRoute,
    required this.alternativeRoute,
    this.isApproved = false,
  });

  final String id;
  final String buildingId;
  final String buildingName;
  final EmergencyType emergencyType;
  final String primaryRoute;
  final String alternativeRoute;
  final bool isApproved;

  EvacuationPlan copyWith({
    String? id,
    String? buildingId,
    String? buildingName,
    EmergencyType? emergencyType,
    String? primaryRoute,
    String? alternativeRoute,
    bool? isApproved,
  }) {
    return EvacuationPlan(
      id: id ?? this.id,
      buildingId: buildingId ?? this.buildingId,
      buildingName: buildingName ?? this.buildingName,
      emergencyType: emergencyType ?? this.emergencyType,
      primaryRoute: primaryRoute ?? this.primaryRoute,
      alternativeRoute: alternativeRoute ?? this.alternativeRoute,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}
