import 'crop.dart';
import 'json.dart';

/// What is wrong with an entry of the crop data.
enum CatalogIssueType {
  /// A companion or antagonist id that no crop has.
  unknownCrop,

  /// A calendar for a zone the data does not declare.
  unknownZone,

  /// A month outside 1–12.
  invalidMonth,

  /// Two crops or two zones share an id.
  duplicateId,

  /// A missing or mistyped field.
  invalidEntry,
}

/// One problem found by [CropCatalog.validate].
class CatalogIssue {
  /// A problem of [type] at [where].
  const CatalogIssue(this.type, this.where, this.detail);

  /// Kind of problem.
  final CatalogIssueType type;

  /// Location such as `crops[2]` or a crop id.
  final String where;

  /// The offending value or a short explanation.
  final String detail;

  @override
  String toString() => '${type.name} at $where: $detail';
}

/// The crops and climate zones an app works with.
class CropCatalog {
  CropCatalog._(Map<String, ClimateZone> zones, Map<String, Crop> crops)
      : _zones = Map.unmodifiable(zones),
        _crops = Map.unmodifiable(crops);

  /// Builds a catalog, throwing [FormatException] on any [CatalogIssue].
  factory CropCatalog({
    List<ClimateZone> zones = const [],
    List<Crop> crops = const [],
  }) {
    _throwIfAny(_check(zones, crops));
    return CropCatalog._(
      {for (final z in zones) z.id: z},
      {for (final c in crops) c.id: c},
    );
  }

  /// Reads a document written by [toJson].
  factory CropCatalog.fromJson(Map<String, Object?> json) {
    final issues = <CatalogIssue>[];
    final (zones, crops) = _readAll(json, issues);
    _throwIfAny(issues);
    return CropCatalog(zones: zones, crops: crops);
  }

  /// Reads the text of a `crops.json` file.
  factory CropCatalog.parse(String source) =>
      CropCatalog.fromJson(decodeObject(source));

  /// Lists every problem in the text of a `crops.json` file.
  ///
  /// Throws [FormatException] if [source] is not a version 1 document with
  /// lists for `zones` and `crops`. An entry that cannot be read is reported
  /// once and skipped, so references to it show up as unknown too.
  static List<CatalogIssue> validate(String source) {
    final issues = <CatalogIssue>[];
    final (zones, crops) = _readAll(decodeObject(source), issues);
    return issues..addAll(_check(zones, crops));
  }

  final Map<String, ClimateZone> _zones;
  final Map<String, Crop> _crops;

  /// All zones in data order.
  Iterable<ClimateZone> get zones => _zones.values;

  /// All crops in data order, user crops last.
  Iterable<Crop> get crops => _crops.values;

  /// The crop with [id], or null.
  Crop? operator [](String id) => _crops[id];

  /// The zone with [id], or null.
  ClimateZone? zone(String id) => _zones[id];

  /// A new catalog with [custom] added; ids must not be taken yet.
  CropCatalog withCustomCrops(CustomCrops custom) => CropCatalog(
        zones: zones.toList(),
        crops: [...crops, ...custom.crops],
      );

  /// A copy with some fields replaced.
  CropCatalog copyWith({List<ClimateZone>? zones, List<Crop>? crops}) =>
      CropCatalog(
        zones: zones ?? this.zones.toList(),
        crops: crops ?? this.crops.toList(),
      );

  /// Returns a JSON-ready document.
  Map<String, Object?> toJson() => {
        'version': 1,
        'zones': [for (final z in zones) z.toJson()],
        'crops': [for (final c in crops) c.toJson()],
      };

  static void _throwIfAny(List<CatalogIssue> issues) {
    if (issues.isNotEmpty) throw FormatException(issues.join('; '));
  }

  static (List<ClimateZone>, List<Crop>) _readAll(
    Map<String, Object?> json,
    List<CatalogIssue> issues,
  ) {
    checkVersion(json);
    List<T> entries<T>(String key, T Function(Map<String, Object?>) parse) {
      final result = <T>[];
      final list = read<List<Object?>?>(json, key) ?? [];
      for (var i = 0; i < list.length; i++) {
        try {
          result.add(parse(asObject(list[i], key)));
        } on FormatException catch (e) {
          final type = e.message.startsWith('month')
              ? CatalogIssueType.invalidMonth
              : CatalogIssueType.invalidEntry;
          issues.add(CatalogIssue(type, '$key[$i]', e.message));
        }
      }
      return result;
    }

    return (
      entries('zones', ClimateZone.fromJson),
      entries('crops', Crop.fromJson),
    );
  }

  static List<CatalogIssue> _check(List<ClimateZone> zones, List<Crop> crops) {
    final issues = <CatalogIssue>[];
    final zoneIds = <String>{};
    for (final zone in zones) {
      if (!zoneIds.add(zone.id)) {
        issues
            .add(CatalogIssue(CatalogIssueType.duplicateId, 'zones', zone.id));
      }
    }
    final cropIds = <String>{};
    for (final crop in crops) {
      if (!cropIds.add(crop.id)) {
        issues
            .add(CatalogIssue(CatalogIssueType.duplicateId, 'crops', crop.id));
      }
    }
    for (final crop in crops) {
      for (final other in {...crop.companions, ...crop.antagonists}) {
        if (!cropIds.contains(other)) {
          issues.add(
            CatalogIssue(CatalogIssueType.unknownCrop, crop.id, other),
          );
        }
      }
      for (final zoneId in crop.calendar.keys) {
        if (!zoneIds.contains(zoneId)) {
          issues.add(
            CatalogIssue(CatalogIssueType.unknownZone, crop.id, zoneId),
          );
        }
      }
    }
    return issues;
  }
}

/// Crops the user added, saved apart from the shipped data.
class CustomCrops {
  /// Holds [crops]; their references are checked when merged into a catalog.
  CustomCrops([List<Crop> crops = const []])
      : crops = List.unmodifiable(crops) {
    if ({for (final c in crops) c.id}.length != crops.length) {
      throw ArgumentError('custom crop ids must be unique');
    }
  }

  /// Reads a document written by [toJson].
  factory CustomCrops.fromJson(Map<String, Object?> json) {
    checkVersion(json);
    final crops = [
      for (final item in read<List<Object?>>(json, 'crops'))
        Crop.fromJson(asObject(item, 'crops')),
    ];
    if ({for (final c in crops) c.id}.length != crops.length) {
      throw const FormatException('duplicate custom crop id');
    }
    return CustomCrops(crops);
  }

  /// The user's crops.
  final List<Crop> crops;

  /// A copy with another list of crops.
  CustomCrops copyWith({List<Crop>? crops}) => CustomCrops(crops ?? this.crops);

  /// Returns a JSON-ready document.
  Map<String, Object?> toJson() => {
        'version': 1,
        'crops': [for (final c in crops) c.toJson()],
      };
}
