import 'package:material_ui/material_ui.dart';

enum PlaceCategory { policeBooth, helpDesk, wellLitPublicPlace }

extension PlaceCategoryX on PlaceCategory {
  String get storageValue {
    switch (this) {
      case PlaceCategory.policeBooth:
        return 'police_booth';
      case PlaceCategory.helpDesk:
        return 'help_desk';
      case PlaceCategory.wellLitPublicPlace:
        return 'well_lit_public_place';
    }
  }

  String get label {
    switch (this) {
      case PlaceCategory.policeBooth:
        return 'Police Booth';
      case PlaceCategory.helpDesk:
        return 'Help Desk';
      case PlaceCategory.wellLitPublicPlace:
        return 'Well-Lit Public Place';
    }
  }

  IconData get icon {
    switch (this) {
      case PlaceCategory.policeBooth:
        return Icons.local_police_rounded;
      case PlaceCategory.helpDesk:
        return Icons.support_agent_rounded;
      case PlaceCategory.wellLitPublicPlace:
        return Icons.light_mode_rounded;
    }
  }
}

PlaceCategory placeCategoryFromStorage(String? value) {
  for (final category in PlaceCategory.values) {
    if (category.storageValue == value) return category;
  }
  return PlaceCategory.helpDesk;
}

class SafePlace {
  const SafePlace({
    this.id,
    required this.name,
    required this.area,
    required this.address,
    required this.category,
    required this.openingHours,
    this.notes = '',
    this.latitude,
    this.longitude,
    this.isSaved = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String name;
  final String area;
  final String address;
  final PlaceCategory category;
  final String openingHours;
  final String notes;
  final double? latitude;
  final double? longitude;
  final bool isSaved;
  final int createdAt;
  final int updatedAt;

  bool get hasCoordinates => latitude != null && longitude != null;

  SafePlace copyWith({
    int? id,
    String? name,
    String? area,
    String? address,
    PlaceCategory? category,
    String? openingHours,
    String? notes,
    double? latitude,
    double? longitude,
    bool clearCoordinates = false,
    bool? isSaved,
    int? createdAt,
    int? updatedAt,
  }) {
    return SafePlace(
      id: id ?? this.id,
      name: name ?? this.name,
      area: area ?? this.area,
      address: address ?? this.address,
      category: category ?? this.category,
      openingHours: openingHours ?? this.openingHours,
      notes: notes ?? this.notes,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
      isSaved: isSaved ?? this.isSaved,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'area': area,
      'address': address,
      'category': category.storageValue,
      'opening_hours': openingHours,
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
      'is_saved': isSaved ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory SafePlace.fromMap(Map<String, Object?> map) {
    return SafePlace(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      area: (map['area'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      category: placeCategoryFromStorage(map['category'] as String?),
      openingHours: (map['opening_hours'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      isSaved: (map['is_saved'] as int? ?? 0) == 1,
      createdAt: (map['created_at'] as int?) ?? 0,
      updatedAt: (map['updated_at'] as int?) ?? 0,
    );
  }
}
