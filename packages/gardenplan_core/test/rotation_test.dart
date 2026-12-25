import 'dart:convert';

import 'package:gardenplan_core/gardenplan_core.dart';
import 'package:test/test.dart';

import 'fixture.dart';

void main() {
  final catalog = fixture();
  const cell = (column: 0, row: 0);
  GardenBed bed(String crop) =>
      GardenBed(columns: 1, rows: 1).place(cell, crop);

  test('same family back to back warns', () {
    final warning = rotationWarnings(
      BedHistory([bed('alpha'), bed('beta')]),
      catalog,
    ).single;
    expect(warning.family, 'red');
    expect(warning.previousCropId, 'alpha');
    expect(warning.seasonsAgo, 1);
  });

  test('gap controls how far back to look', () {
    final history = BedHistory([bed('alpha'), bed('gamma'), bed('alpha')]);
    expect(rotationWarnings(history, catalog), isEmpty);
    expect(rotationWarnings(history, catalog, gap: 2).single.seasonsAgo, 2);
    expect(() => rotationWarnings(history, catalog, gap: 0), throwsRangeError);
  });

  test('short history and unknown crops are quiet', () {
    expect(rotationWarnings(BedHistory(), catalog), isEmpty);
    expect(rotationWarnings(BedHistory([bed('alpha')]), catalog), isEmpty);
    expect(
      rotationWarnings(BedHistory([bed('ghost'), bed('ghost')]), catalog),
      isEmpty,
    );
  });

  test('JSON round trip', () {
    final history = BedHistory([bed('alpha'), bed('beta')]);
    final copy = BedHistory.fromJson(
      jsonDecode(jsonEncode(history.toJson())) as Map<String, Object?>,
    );
    expect(copy.seasons.map((s) => s.cropAt(cell)), ['alpha', 'beta']);
    expect(
      () => BedHistory.fromJson({'version': 1}),
      throwsFormatException,
    );
  });
}
