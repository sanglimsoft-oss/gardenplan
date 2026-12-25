import 'dart:convert';

import 'package:gardenplan_core/gardenplan_core.dart';

import 'catalog.dart';

class Garden {
  const Garden({required this.id, required this.name, required this.bed});

  factory Garden.fromJson(Map<String, Object?> json) => Garden(
    id: json['id']! as String,
    name: json['name']! as String,
    bed: GardenBed.fromJson(json['bed']! as Map<String, Object?>),
  );

  final String id;
  final String name;
  final GardenBed bed;

  Garden copyWith({String? name, GardenBed? bed}) =>
      Garden(id: id, name: name ?? this.name, bed: bed ?? this.bed);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'bed': bed.toJson(),
  };
}

/// Everything the user made; saved as one JSON document.
class AppData {
  const AppData({
    this.gardens = const [],
    this.custom = const [],
    this.customSun = const {},
    this.zoneId = 'usda-5-6',
    this.inches = false,
  });

  factory AppData.decode(String source) {
    final json = jsonDecode(source) as Map<String, Object?>;
    return AppData(
      gardens: [
        for (final g in json['gardens']! as List<Object?>)
          Garden.fromJson(g! as Map<String, Object?>),
      ],
      custom: CustomCrops.fromJson(json['custom']! as Map<String, Object?>)
          .crops,
      customSun: {
        for (final e in (json['customSun']! as Map<String, Object?>).entries)
          e.key: Sun.values.byName(e.value! as String),
      },
      zoneId: json['zone']! as String,
      inches: json['inches']! as bool,
    );
  }

  final List<Garden> gardens;
  final List<Crop> custom;
  final Map<String, Sun> customSun;
  final String zoneId;
  final bool inches;

  Garden? garden(String id) {
    for (final g in gardens) {
      if (g.id == id) return g;
    }
    return null;
  }

  AppData copyWith({
    List<Garden>? gardens,
    List<Crop>? custom,
    Map<String, Sun>? customSun,
    String? zoneId,
    bool? inches,
  }) => AppData(
    gardens: gardens ?? this.gardens,
    custom: custom ?? this.custom,
    customSun: customSun ?? this.customSun,
    zoneId: zoneId ?? this.zoneId,
    inches: inches ?? this.inches,
  );

  String encode() => jsonEncode({
    'version': 1,
    'gardens': [for (final g in gardens) g.toJson()],
    'custom': CustomCrops(custom).toJson(),
    'customSun': {for (final e in customSun.entries) e.key: e.value.name},
    'zone': zoneId,
    'inches': inches,
  });
}
