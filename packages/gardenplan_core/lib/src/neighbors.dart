import 'catalog.dart';
import 'garden.dart';

/// How two crops get along.
enum Compatibility {
  /// They help each other.
  good,

  /// They should be kept apart.
  bad,

  /// The data says nothing.
  neutral,
}

/// Relation between two crops, listed by either side.
///
/// A warning wins: if one side says bad, the result is [Compatibility.bad]
/// even when the other says good. Unknown ids and a crop next to itself are
/// neutral.
Compatibility compatibility(CropCatalog catalog, String a, String b) {
  final first = catalog[a];
  final second = catalog[b];
  if (first == null || second == null || a == b) return Compatibility.neutral;
  if (first.antagonists.contains(b) || second.antagonists.contains(a)) {
    return Compatibility.bad;
  }
  if (first.companions.contains(b) || second.companions.contains(a)) {
    return Compatibility.good;
  }
  return Compatibility.neutral;
}

/// Two adjacent cells whose crops are known to be good or bad together.
class NeighborPair {
  /// A pair of cells and their relation.
  const NeighborPair({
    required this.first,
    required this.second,
    required this.firstCrop,
    required this.secondCrop,
    required this.relation,
  });

  /// The cell that comes first in reading order.
  final CellPos first;

  /// The other cell.
  final CellPos second;

  /// Crop at [first].
  final String firstCrop;

  /// Crop at [second].
  final String secondCrop;

  /// Good or bad.
  final Compatibility relation;
}

/// Every good or bad pair of neighbors, each listed once.
///
/// Cells count as neighbors when they share a side, or also a corner when
/// [diagonal] is true. Pairs are ordered by their first cell.
List<NeighborPair> neighborPairs(
  GardenBed bed,
  CropCatalog catalog, {
  bool diagonal = false,
}) {
  // Looking only right and down visits each pair exactly once.
  final steps = [
    (column: 1, row: 0),
    if (diagonal) (column: -1, row: 1),
    (column: 0, row: 1),
    if (diagonal) (column: 1, row: 1),
  ];
  final occupied = bed.cells.keys.toList()
    ..sort(
      (a, b) => a.row != b.row ? a.row - b.row : a.column - b.column,
    );
  final pairs = <NeighborPair>[];
  for (final pos in occupied) {
    final crop = bed.cells[pos]!;
    for (final step in steps) {
      final next = (column: pos.column + step.column, row: pos.row + step.row);
      final other = bed.cells[next];
      if (other == null) continue;
      final relation = compatibility(catalog, crop, other);
      if (relation == Compatibility.neutral) continue;
      pairs.add(
        NeighborPair(
          first: pos,
          second: next,
          firstCrop: crop,
          secondCrop: other,
          relation: relation,
        ),
      );
    }
  }
  return pairs;
}

/// Only the bad pairs of [neighborPairs].
List<NeighborPair> conflicts(
  GardenBed bed,
  CropCatalog catalog, {
  bool diagonal = false,
}) =>
    [
      for (final pair in neighborPairs(bed, catalog, diagonal: diagonal))
        if (pair.relation == Compatibility.bad) pair,
    ];
