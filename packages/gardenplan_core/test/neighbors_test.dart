import 'package:gardenplan_core/gardenplan_core.dart';
import 'package:test/test.dart';

import 'fixture.dart';

void main() {
  final catalog = fixture();

  test('relations work from both sides', () {
    expect(compatibility(catalog, 'alpha', 'beta'), Compatibility.good);
    expect(compatibility(catalog, 'beta', 'alpha'), Compatibility.good);
    expect(compatibility(catalog, 'alpha', 'gamma'), Compatibility.bad);
    expect(compatibility(catalog, 'beta', 'gamma'), Compatibility.neutral);
    expect(compatibility(catalog, 'alpha', 'ghost'), Compatibility.neutral);
  });

  test('bad wins over good', () {
    final mixed = CropCatalog(
      crops: [
        Crop(id: 'a', name: 'A', spacingCm: 1, companions: {'b'}),
        Crop(id: 'b', name: 'B', spacingCm: 1, antagonists: {'a'}),
      ],
    );
    expect(compatibility(mixed, 'a', 'b'), Compatibility.bad);
  });

  test('sides only unless diagonal', () {
    // alpha beta
    // .     gamma
    final bed = GardenBed(columns: 2, rows: 2, cells: {
      (column: 0, row: 0): 'alpha',
      (column: 1, row: 0): 'beta',
      (column: 1, row: 1): 'gamma',
    });
    final straight = neighborPairs(bed, catalog);
    expect(straight.map((p) => p.relation), [Compatibility.good]);
    expect(conflicts(bed, catalog), isEmpty);
    final bad = conflicts(bed, catalog, diagonal: true).single;
    expect(bad.firstCrop, 'alpha');
    expect(bad.second, (column: 1, row: 1));
  });

  test('anti-diagonal pair is found once', () {
    final bed = GardenBed(columns: 2, rows: 2, cells: {
      (column: 1, row: 0): 'alpha',
      (column: 0, row: 1): 'gamma',
    });
    expect(conflicts(bed, catalog, diagonal: true), hasLength(1));
    expect(conflicts(bed, catalog), isEmpty);
  });
}
