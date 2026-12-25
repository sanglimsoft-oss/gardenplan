import 'dart:math' as math;

import 'json.dart';

/// Largest number of columns or rows a bed may have.
const maxBedSide = 200;

/// A cell of the grid, counted from the top left starting at zero.
typedef CellPos = ({int column, int row});

/// How many plants of one crop fit in a square cell, planted in a square grid.
///
/// Returns 0 when [spacingCm] is wider than the cell; see [cellsPerPlant].
int plantsPerCell({required double cellSizeCm, required double spacingCm}) {
  final perSide =
      (_positive(cellSizeCm, 'cellSizeCm') / _positive(spacingCm, 'spacingCm') +
              1e-9)
          .floor();
  return perSide * perSide;
}

/// How many cells one plant needs: 1 unless [spacingCm] is wider than a cell.
int cellsPerPlant({required double cellSizeCm, required double spacingCm}) {
  final perSide =
      (_positive(spacingCm, 'spacingCm') / _positive(cellSizeCm, 'cellSizeCm') -
              1e-9)
          .ceil();
  final side = math.max(1, perSide);
  return side * side;
}

double _positive(double value, String name) {
  if (value > 0 && value.isFinite) return value;
  throw ArgumentError.value(value, name, 'must be positive');
}

/// The outcome of a resize, computed before anything changes.
class ResizePlan {
  ResizePlan._(this.result, Map<CellPos, String> lost)
      : lost = Map.unmodifiable(lost);

  /// The bed after resizing.
  final GardenBed result;

  /// Crop ids by position that would disappear.
  final Map<CellPos, String> lost;
}

/// An immutable grid of square cells, each empty or holding one crop id.
class GardenBed {
  /// Creates a bed of [columns] by [rows] cells of [cellSizeCm].
  GardenBed({
    required this.columns,
    required this.rows,
    this.cellSizeCm = 30,
    Map<CellPos, String> cells = const {},
  }) : cells = Map.unmodifiable(cells) {
    RangeError.checkValueInInterval(columns, 1, maxBedSide, 'columns');
    RangeError.checkValueInInterval(rows, 1, maxBedSide, 'rows');
    _positive(cellSizeCm, 'cellSizeCm');
    for (final entry in cells.entries) {
      _check(entry.key);
      if (entry.value.isEmpty) throw ArgumentError('crop id is empty');
    }
  }

  /// Reads a document written by [toJson].
  factory GardenBed.fromJson(Map<String, Object?> json) {
    checkVersion(json);
    final cells = <CellPos, String>{};
    for (final item in read<List<Object?>>(json, 'cells')) {
      final cell = asObject(item, 'cells');
      final pos =
          (column: read<int>(cell, 'column'), row: read<int>(cell, 'row'));
      if (cells.containsKey(pos)) {
        throw const FormatException('cell listed twice');
      }
      cells[pos] = read<String>(cell, 'crop');
    }
    try {
      return GardenBed(
        columns: read<int>(json, 'columns'),
        rows: read<int>(json, 'rows'),
        cellSizeCm: read<num>(json, 'cellSizeCm').toDouble(),
        cells: cells,
      );
    } on ArgumentError catch (e) {
      throw FormatException('invalid bed: ${e.message}');
    }
  }

  /// Width in cells.
  final int columns;

  /// Height in cells.
  final int rows;

  /// Side of one cell in centimetres.
  final double cellSizeCm;

  /// Crop ids of the occupied cells.
  final Map<CellPos, String> cells;

  /// Whether [pos] is on the grid.
  bool contains(CellPos pos) =>
      pos.column >= 0 && pos.column < columns && pos.row >= 0 && pos.row < rows;

  /// The crop at [pos], or null if the cell is empty.
  String? cropAt(CellPos pos) {
    _check(pos);
    return cells[pos];
  }

  /// A bed with [cropId] at [pos], replacing what was there.
  GardenBed place(CellPos pos, String cropId) =>
      copyWith(cells: {...cells, pos: cropId});

  /// A bed with the cell at [pos] emptied.
  GardenBed remove(CellPos pos) {
    _check(pos);
    return copyWith(cells: {...cells}..remove(pos));
  }

  /// Works out a resize anchored at the top left without applying it.
  ResizePlan planResize({required int columns, required int rows}) {
    bool fits(CellPos p) => p.column < columns && p.row < rows;
    final result = GardenBed(
      columns: columns,
      rows: rows,
      cellSizeCm: cellSizeCm,
      cells: {
        for (final e in cells.entries)
          if (fits(e.key)) e.key: e.value,
      },
    );
    return ResizePlan._(result, {
      for (final e in cells.entries)
        if (!fits(e.key)) e.key: e.value,
    });
  }

  /// A copy with some fields replaced; every cell must still fit.
  GardenBed copyWith({
    int? columns,
    int? rows,
    double? cellSizeCm,
    Map<CellPos, String>? cells,
  }) =>
      GardenBed(
        columns: columns ?? this.columns,
        rows: rows ?? this.rows,
        cellSizeCm: cellSizeCm ?? this.cellSizeCm,
        cells: cells ?? this.cells,
      );

  /// Returns a JSON-ready document.
  Map<String, Object?> toJson() => {
        'version': 1,
        'columns': columns,
        'rows': rows,
        'cellSizeCm': cellSizeCm,
        'cells': [
          for (final e in cells.entries)
            {'column': e.key.column, 'row': e.key.row, 'crop': e.value},
        ],
      };

  void _check(CellPos pos) {
    if (!contains(pos)) {
      throw RangeError('cell (${pos.column}, ${pos.row}) is off the bed');
    }
  }
}
