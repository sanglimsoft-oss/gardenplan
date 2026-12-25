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

  /// Repairs what would break the screens: an unknown zone, two beds with the
  /// same id, or custom crops that collide with or point at missing crops.
  AppData sanitized(CropCatalog base) {
    final crops = [
      for (final c in custom)
        if (base[c.id] == null) c,
    ];
    final known = {
      for (final c in base.crops) c.id,
      for (final c in crops) c.id,
    };
    final ids = <String>{};
    return copyWith(
      gardens: [
        for (final g in gardens)
          if (ids.add(g.id)) g,
      ],
      custom: [
        for (final c in crops)
          c.copyWith(
            companions: c.companions.intersection(known),
            antagonists: c.antagonists.intersection(known),
            calendar: {
              for (final e in c.calendar.entries)
                if (base.zone(e.key) != null) e.key: e.value,
            },
          ),
      ],
      zoneId: base.zone(zoneId) == null ? 'usda-5-6' : zoneId,
    );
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
