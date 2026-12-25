import 'dart:convert';

import 'package:gardenplan_core/gardenplan_core.dart';
import 'package:test/test.dart';

void main() {
  const origin = (column: 0, row: 0);
  const corner = (column: 2, row: 1);

  test('plants and cells per plant', () {
    expect(plantsPerCell(cellSizeCm: 30, spacingCm: 10), 9);
    expect(plantsPerCell(cellSizeCm: 30, spacingCm: 12), 4);
    expect(plantsPerCell(cellSizeCm: 30, spacingCm: 30), 1);
    expect(plantsPerCell(cellSizeCm: 30, spacingCm: 45), 0);
    // 0.3 / 0.1 is slightly below 3 in floating point.
    expect(plantsPerCell(cellSizeCm: 0.3, spacingCm: 0.1), 9);
    expect(cellsPerPlant(cellSizeCm: 30, spacingCm: 10), 1);
    expect(cellsPerPlant(cellSizeCm: 30, spacingCm: 45), 4);
    expect(cellsPerPlant(cellSizeCm: 30, spacingCm: 60), 4);
    expect(
      () => plantsPerCell(cellSizeCm: 30, spacingCm: 0),
      throwsArgumentError,
    );
  });

  test('place and remove leave the original alone', () {
    final empty = GardenBed(columns: 3, rows: 2);
    final planted = empty.place(corner, 'alpha');
    expect(empty.cropAt(corner), isNull);
    expect(planted.cropAt(corner), 'alpha');
    expect(planted.remove(corner).cells, isEmpty);
    expect(() => empty.place((column: 3, row: 0), 'a'), throwsRangeError);
    expect(() => empty.cropAt((column: -1, row: 0)), throwsRangeError);
  });

  test('resize reports lost crops first', () {
    final bed = GardenBed(columns: 3, rows: 2)
        .place(origin, 'alpha')
        .place(corner, 'beta');
    final plan = bed.planResize(columns: 2, rows: 2);
    expect(plan.lost, {corner: 'beta'});
    expect(plan.result.cells, {origin: 'alpha'});
    expect(bed.cells.length, 2);
    expect(bed.planResize(columns: 5, rows: 5).lost, isEmpty);
    expect(() => bed.planResize(columns: 0, rows: 1), throwsRangeError);
  });

  test('JSON round trip and broken input', () {
    final bed =
        GardenBed(columns: 3, rows: 2, cellSizeCm: 25).place(corner, 'alpha');
    final json = jsonDecode(jsonEncode(bed.toJson())) as Map<String, Object?>;
    final copy = GardenBed.fromJson(json);
    expect(copy.cellSizeCm, 25);
    expect(copy.cells, {corner: 'alpha'});
    for (final broken in <Map<String, Object?>>[
      {...json, 'version': 2},
      {...json, 'columns': 1},
      {...json, 'rows': 1000},
      {...json, 'cells': 'x'},
      {
        ...json,
        'cells': [
          {'column': 0, 'row': 0, 'crop': 'a'},
          {'column': 0, 'row': 0, 'crop': 'b'},
        ],
      },
    ]) {
      expect(() => GardenBed.fromJson(broken), throwsFormatException);
    }
  });
}
