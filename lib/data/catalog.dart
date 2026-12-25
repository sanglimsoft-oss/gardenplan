import 'dart:convert';

import 'package:gardenplan_core/gardenplan_core.dart';

/// Whether a crop wants full sun or also grows in part shade.
enum Sun { full, partial }

/// The bundled crop data plus the fields the core package does not know.
class BaseCatalog {
  BaseCatalog({
    required this.catalog,
    required this.koreanNames,
    required this.sun,
  });

  factory BaseCatalog.parse(String source) {
    final koreanNames = <String, String>{};
    final sun = <String, Sun>{};
    final doc = jsonDecode(source) as Map<String, Object?>;
    for (final item in doc['crops']! as List<Object?>) {
      final crop = item! as Map<String, Object?>;
      final id = crop['id']! as String;
      koreanNames[id] = crop['nameKo']! as String;
      sun[id] = Sun.values.byName(crop['sun']! as String);
    }
    return BaseCatalog(
      catalog: CropCatalog.parse(source),
      koreanNames: koreanNames,
      sun: sun,
    );
  }

  final CropCatalog catalog;
  final Map<String, String> koreanNames;
  final Map<String, Sun> sun;
}
