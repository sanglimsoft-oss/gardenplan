import 'catalog.dart';
import 'crop.dart';
import 'month.dart';

/// Something to do with one crop in a given month.
class GardenTask {
  /// [activity] for the crop [cropId].
  const GardenTask(this.cropId, this.activity);

  /// Which crop.
  final String cropId;

  /// What to do.
  final Activity activity;

  @override
  bool operator ==(Object other) =>
      other is GardenTask &&
      other.cropId == cropId &&
      other.activity == activity;

  @override
  int get hashCode => Object.hash(cropId, activity);

  @override
  String toString() => '${activity.name} $cropId';
}

/// The tasks of [month] in the zone [zoneId], ordered by activity then crop.
///
/// Pass [cropIds] to limit the list, for example to the crops in a bed. Crops
/// without a calendar for the zone are left out. Throws [ArgumentError] if the
/// catalog has no such zone.
List<GardenTask> tasksFor(
  CropCatalog catalog, {
  required String zoneId,
  required int month,
  Hemisphere hemisphere = Hemisphere.north,
  Iterable<String>? cropIds,
}) {
  checkMonth(month);
  if (catalog.zone(zoneId) == null) {
    throw ArgumentError.value(zoneId, 'zoneId', 'unknown zone');
  }
  // Southern months are northern months moved by half a year, so look up the
  // northern equivalent instead of rewriting every range.
  final lookup = hemisphere == Hemisphere.south ? shiftMonth(month, 6) : month;
  final wanted = cropIds?.toSet();
  return [
    for (final activity in Activity.values)
      for (final crop in catalog.crops)
        if (wanted == null || wanted.contains(crop.id))
          if (crop.calendar[zoneId]
                  ?.rangesOf(activity)
                  .any((r) => r.contains(lookup)) ??
              false)
            GardenTask(crop.id, activity),
  ];
}

/// [tasksFor] for every month, keyed 1–12.
Map<int, List<GardenTask>> yearPlan(
  CropCatalog catalog, {
  required String zoneId,
  Hemisphere hemisphere = Hemisphere.north,
  Iterable<String>? cropIds,
}) {
  final wanted = cropIds?.toSet();
  return {
    for (var month = 1; month <= 12; month++)
      month: tasksFor(
        catalog,
        zoneId: zoneId,
        month: month,
        hemisphere: hemisphere,
        cropIds: wanted,
      ),
  };
}
