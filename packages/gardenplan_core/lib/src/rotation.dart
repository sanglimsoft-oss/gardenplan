import 'catalog.dart';
import 'garden.dart';
import 'json.dart';

/// Past and current plantings of one bed, oldest first.
class BedHistory {
  /// Holds one [GardenBed] per season.
  BedHistory([List<GardenBed> seasons = const []])
      : seasons = List.unmodifiable(seasons);

  /// Reads a document written by [toJson].
  factory BedHistory.fromJson(Map<String, Object?> json) {
    checkVersion(json);
    return BedHistory([
      for (final item in read<List<Object?>>(json, 'seasons'))
        GardenBed.fromJson(asObject(item, 'seasons')),
    ]);
  }

  /// The bed in each season; the last one is the current plan.
  final List<GardenBed> seasons;

  /// A copy with another list of seasons.
  BedHistory copyWith({List<GardenBed>? seasons}) =>
      BedHistory(seasons ?? this.seasons);

  /// Returns a JSON-ready document.
  Map<String, Object?> toJson() => {
        'version': 1,
        'seasons': [for (final s in seasons) s.toJson()],
      };
}

/// A cell that gets the same plant family again too soon.
class RotationWarning {
  /// Describes the repeat found at [cell].
  const RotationWarning({
    required this.cell,
    required this.family,
    required this.cropId,
    required this.previousCropId,
    required this.seasonsAgo,
  });

  /// Where it happens.
  final CellPos cell;

  /// The repeated family.
  final String family;

  /// Crop planned now.
  final String cropId;

  /// Crop of the same family grown there before.
  final String previousCropId;

  /// 1 means the season right before the current one.
  final int seasonsAgo;
}

/// Checks the latest season of [history] against the [gap] seasons before it.
///
/// One warning per cell, for the most recent repeat. Crops that are unknown or
/// have no family never warn. Cells are matched by position.
List<RotationWarning> rotationWarnings(
  BedHistory history,
  CropCatalog catalog, {
  int gap = 1,
}) {
  if (gap < 1) throw RangeError.range(gap, 1, null, 'gap');
  final seasons = history.seasons;
  if (seasons.isEmpty) return [];
  final warnings = <RotationWarning>[];
  for (final entry in seasons.last.cells.entries) {
    final family = catalog[entry.value]?.family;
    if (family == null) continue;
    for (var ago = 1; ago <= gap && ago < seasons.length; ago++) {
      final previous = seasons[seasons.length - 1 - ago].cells[entry.key];
      if (previous == null || catalog[previous]?.family != family) continue;
      warnings.add(
        RotationWarning(
          cell: entry.key,
          family: family,
          cropId: entry.value,
          previousCropId: previous,
          seasonsAgo: ago,
        ),
      );
      break;
    }
  }
  return warnings;
}
