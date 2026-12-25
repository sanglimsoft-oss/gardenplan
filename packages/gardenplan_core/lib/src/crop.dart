import 'json.dart';
import 'month.dart';

/// A kind of work in the sowing calendar.
enum Activity {
  /// Sowing seed.
  sow,

  /// Moving seedlings outside.
  transplant,

  /// Picking the crop.
  harvest,
}

/// A climate zone the user chooses from.
class ClimateZone {
  /// A zone identified by [id] and shown as [name].
  const ClimateZone({required this.id, required this.name});

  /// Reads a zone written by [toJson].
  factory ClimateZone.fromJson(Map<String, Object?> json) {
    final zone = ClimateZone(
      id: read<String>(json, 'id'),
      name: read<String>(json, 'name'),
    );
    if (zone.id.isEmpty) throw const FormatException('zone id is empty');
    return zone;
  }

  /// Stable identifier.
  final String id;

  /// Display name.
  final String name;

  /// A copy with some fields replaced.
  ClimateZone copyWith({String? id, String? name}) =>
      ClimateZone(id: id ?? this.id, name: name ?? this.name);

  /// Returns a JSON-ready map.
  Map<String, Object?> toJson() => {'id': id, 'name': name};
}

/// When one crop is sown, transplanted and harvested in one climate zone.
class CropCalendar {
  /// A calendar written for the northern hemisphere.
  CropCalendar({
    List<MonthRange> sow = const [],
    List<MonthRange> transplant = const [],
    List<MonthRange> harvest = const [],
  })  : sow = List.unmodifiable(sow),
        transplant = List.unmodifiable(transplant),
        harvest = List.unmodifiable(harvest);

  /// Reads a calendar written by [toJson]; missing activities are empty.
  factory CropCalendar.fromJson(Map<String, Object?> json) {
    List<MonthRange> ranges(Activity activity) => [
          for (final item in read<List<Object?>?>(json, activity.name) ?? [])
            MonthRange.fromJson(asObject(item, activity.name)),
        ];
    return CropCalendar(
      sow: ranges(Activity.sow),
      transplant: ranges(Activity.transplant),
      harvest: ranges(Activity.harvest),
    );
  }

  /// Sowing periods.
  final List<MonthRange> sow;

  /// Transplanting periods.
  final List<MonthRange> transplant;

  /// Harvest periods.
  final List<MonthRange> harvest;

  /// The periods of [activity].
  List<MonthRange> rangesOf(Activity activity) => switch (activity) {
        Activity.sow => sow,
        Activity.transplant => transplant,
        Activity.harvest => harvest,
      };

  /// A copy with some fields replaced.
  CropCalendar copyWith({
    List<MonthRange>? sow,
    List<MonthRange>? transplant,
    List<MonthRange>? harvest,
  }) =>
      CropCalendar(
        sow: sow ?? this.sow,
        transplant: transplant ?? this.transplant,
        harvest: harvest ?? this.harvest,
      );

  /// Returns a JSON-ready map.
  Map<String, Object?> toJson() => {
        for (final activity in Activity.values)
          activity.name: [for (final r in rangesOf(activity)) r.toJson()],
      };
}

/// A crop from the data file or one the user added.
class Crop {
  /// Describes a crop; [spacingCm] is the distance between two plants.
  Crop({
    required this.id,
    required this.name,
    required this.spacingCm,
    this.family,
    Set<String> companions = const {},
    Set<String> antagonists = const {},
    Map<String, CropCalendar> calendar = const {},
  })  : companions = Set.unmodifiable(companions),
        antagonists = Set.unmodifiable(antagonists),
        calendar = Map.unmodifiable(calendar) {
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'is empty');
    if (!(spacingCm > 0 && spacingCm.isFinite)) {
      throw ArgumentError.value(spacingCm, 'spacingCm', 'must be positive');
    }
    if (family == '') throw ArgumentError.value(family, 'family', 'is empty');
  }

  /// Reads a crop written by [toJson]. References are not checked here.
  factory Crop.fromJson(Map<String, Object?> json) {
    Set<String> ids(String key) => {
          for (final item in read<List<Object?>?>(json, key) ?? [])
            item is String
                ? item
                : throw FormatException('"$key" must list crop ids'),
        };
    final calendar = read<Map<String, Object?>?>(json, 'calendar') ?? {};
    try {
      return Crop(
        id: read<String>(json, 'id'),
        name: read<String>(json, 'name'),
        spacingCm: read<num>(json, 'spacingCm').toDouble(),
        family: read<String?>(json, 'family'),
        companions: ids('companions'),
        antagonists: ids('antagonists'),
        calendar: {
          for (final entry in calendar.entries)
            entry.key: CropCalendar.fromJson(asObject(entry.value, entry.key)),
        },
      );
    } on ArgumentError catch (e) {
      throw FormatException('invalid crop: ${e.name} ${e.message}');
    }
  }

  /// Stable identifier used by beds and other crops.
  final String id;

  /// Display name.
  final String name;

  /// Distance between plants in centimetres.
  final double spacingCm;

  /// Plant family used for rotation, or null if unknown.
  final String? family;

  /// Ids of crops that do well next to this one.
  final Set<String> companions;

  /// Ids of crops that should not be next to this one.
  final Set<String> antagonists;

  /// Calendar by climate zone id.
  final Map<String, CropCalendar> calendar;

  /// A copy with some fields replaced.
  Crop copyWith({
    String? id,
    String? name,
    double? spacingCm,
    String? family,
    Set<String>? companions,
    Set<String>? antagonists,
    Map<String, CropCalendar>? calendar,
  }) =>
      Crop(
        id: id ?? this.id,
        name: name ?? this.name,
        spacingCm: spacingCm ?? this.spacingCm,
        family: family ?? this.family,
        companions: companions ?? this.companions,
        antagonists: antagonists ?? this.antagonists,
        calendar: calendar ?? this.calendar,
      );

  /// Returns a JSON-ready map.
  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'spacingCm': spacingCm,
        if (family != null) 'family': family,
        'companions': companions.toList(),
        'antagonists': antagonists.toList(),
        'calendar': {
          for (final e in calendar.entries) e.key: e.value.toJson(),
        },
      };
}
