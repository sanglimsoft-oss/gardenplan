import 'package:flutter_test/flutter_test.dart';
import 'package:gardenplan/data/app_data.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

void main() {
  test('closing a season empties the bed and keeps two seasons', () {
    var garden = Garden(
      id: 'g',
      name: 'Bed',
      bed: GardenBed(columns: 2, rows: 2, cells: {(column: 0, row: 0): 'a'}),
    );
    for (var i = 0; i < 3; i++) {
      garden = garden.closeSeason();
    }
    expect(garden.bed.cells, isEmpty);
    expect(garden.past.length, Garden.keptSeasons);

    final saved = AppData(gardens: [garden]).encode();
    expect(AppData.decode(saved).gardens.single.past.length, 2);
  });

  test('a file without history still loads', () {
    final garden = Garden.fromJson(
      Garden(
        id: 'g',
        name: 'Bed',
        bed: GardenBed(columns: 1, rows: 1),
      ).toJson(),
    );
    expect(garden.past, isEmpty);
  });
}
