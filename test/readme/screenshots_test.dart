// Walks through the main screens with made-up data. To save them for the README:
// SHOTS=1 flutter test test/readme
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gardenplan/app.dart';
import 'package:gardenplan/data/app_data.dart';
import 'package:gardenplan/data/catalog.dart';
import 'package:gardenplan/data/providers.dart';
import 'package:gardenplan/data/storage.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

import 'shot.dart';

class _MemoryStorage implements Storage {
  _MemoryStorage(this.content);

  String content;

  @override
  Future<String?> read() async => content;

  @override
  Future<void> write(String value) async => content = value;

  @override
  Future<void> quarantine() async {}
}

/// A bed with one crop name per cell, row by row; null leaves it empty.
Garden _garden(String id, String name, List<List<String?>> rows) => Garden(
  id: id,
  name: name,
  bed: GardenBed(
    columns: rows.first.length,
    rows: rows.length,
    cells: {
      for (final (r, row) in rows.indexed)
        for (final (c, crop) in row.indexed) (column: c, row: r): ?crop,
    },
  ),
);

void main() {
  setUpAll(loadShotFonts);

  testWidgets('screenshots', (tester) async {
    usePhone(tester);
    final storage = _MemoryStorage(
      AppData(
        gardens: [
          _garden('g1', 'South bed', [
            ['tomato', 'basil', 'tomato', 'basil', 'pepper', 'pepper'],
            ['basil', 'tomato', 'basil', 'tomato', 'onion', 'onion'],
            ['lettuce', 'lettuce', 'carrot', 'carrot', 'onion', 'onion'],
            ['lettuce', 'lettuce', 'carrot', 'carrot', 'radish', 'radish'],
            ['spinach', 'spinach', null, null, 'radish', 'radish'],
          ]),
          _garden('g2', 'Balcony box', [
            ['lettuce', 'radish', 'spinach', 'green_onion'],
            ['lettuce', 'radish', 'spinach', 'green_onion'],
          ]),
          _garden('g3', 'Fence row', [
            ['cucumber', 'cucumber', null, 'bell_pepper', 'bell_pepper'],
          ]),
        ],
      ).encode(),
    );
    final source = File('assets/crops.json').readAsStringSync();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageProvider.overrideWithValue(storage),
          baseCatalogProvider.overrideWith((ref) => BaseCatalog.parse(source)),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    await saveShot(tester, 'home');

    await tester.tap(find.text('South bed'));
    await tester.pumpAndSettle();
    await saveShot(tester, 'bed');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    while (find.text('Apr').evaluate().isEmpty) {
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
    }
    await saveShot(tester, 'calendar');
  });
}
