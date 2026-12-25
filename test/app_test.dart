import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';
import 'package:gardenplan/app.dart';
import 'package:gardenplan/data/app_data.dart';
import 'package:gardenplan/data/catalog.dart';
import 'package:gardenplan/data/providers.dart';
import 'package:gardenplan/data/storage.dart';
import 'package:gardenplan/features/gardens/bed_painter.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

class MemoryStorage implements Storage {
  MemoryStorage([this.content]);

  String? content;
  var quarantined = false;

  @override
  Future<String?> read() async => content;

  @override
  Future<void> write(String value) async => content = value;

  @override
  Future<void> quarantine() async => quarantined = true;
}

final _source = File('assets/crops.json').readAsStringSync();

Future<void> _pump(
  WidgetTester tester,
  MemoryStorage storage, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storageProvider.overrideWithValue(storage),
        baseCatalogProvider.overrideWith((ref) => BaseCatalog.parse(_source)),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, String crop) async {
  await tester.enterText(find.byType(TextField), crop);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(SlTile, crop));
  await tester.pumpAndSettle();
}

Future<void> _tapCell(WidgetTester tester, int column, int row) async {
  final origin = tester.getTopLeft(find.byKey(const Key('bed')));
  await tester.tapAt(
    origin + Offset((column + .5) * cellExtent, (row + .5) * cellExtent),
  );
  await tester.pumpAndSettle();
}

String _saved(int columns, Map<CellPos, String> cells) => AppData(
  gardens: [
    Garden(
      id: 'g',
      name: 'A rather long bed name that has to be cut off somewhere',
      bed: GardenBed(columns: columns, rows: 3, cells: cells),
    ),
  ],
).encode();

void main() {
  test('every neighbor id in the crop data is a real crop', () {
    expect(CropCatalog.validate(_source), isEmpty);
    final crops = BaseCatalog.parse(_source).catalog.crops;
    expect(crops.length, inInclusiveRange(60, 80));
  });

  testWidgets('make a bed, place crops, see a bad neighbor, saved', (
    tester,
  ) async {
    final storage = MemoryStorage();
    await _pump(tester, storage);
    await tester.tap(find.text('New bed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await _pick(tester, 'Tomato');
    await _tapCell(tester, 0, 0);
    await _pick(tester, 'Potato');
    await _tapCell(tester, 1, 0);

    expect(find.textContaining('Bad: Tomato'), findsOneWidget);
    final bed = AppData.decode(storage.content!).gardens.single.bed;
    expect(bed.cells, {
      (column: 0, row: 0): 'tomato',
      (column: 1, row: 0): 'potato',
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('shrinking warns before crops are removed', (tester) async {
    final storage = MemoryStorage(_saved(3, {(column: 2, row: 0): 'tomato'}));
    await _pump(tester, storage);
    await tester.tap(find.textContaining('A rather long'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Name and size'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Columns'), '2');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Shrink the bed?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(AppData.decode(storage.content!).gardens.single.bed.columns, 3);
  });

  testWidgets('add my own crop', (tester) async {
    final storage = MemoryStorage();
    await _pump(tester, storage);
    await tester.tap(find.text('Crops'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My crop'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('cropName')), 'Grape');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(AppData.decode(storage.content!).custom.single.name, 'Grape');
  });

  testWidgets('unreadable data is set aside', (tester) async {
    final storage = MemoryStorage('not json');
    await _pump(tester, storage);
    expect(storage.quarantined, isTrue);
  });

  testWidgets('a restart shows the saved bed', (tester) async {
    final storage = MemoryStorage(_saved(3, {(column: 0, row: 0): 'tomato'}));
    await _pump(tester, storage);
    expect(find.textContaining('3 × 3 · Tomato'), findsOneWidget);
  });

  testWidgets('broken references in saved data are repaired', (tester) async {
    final storage = MemoryStorage(
      AppData(
        zoneId: 'nowhere',
        custom: [
          Crop(
            id: 'custom_1',
            name: 'Grape',
            spacingCm: 30,
            companions: {'gone'},
          ),
        ],
      ).encode(),
    );
    await _pump(tester, storage);
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(storage.quarantined, isFalse);
    expect(find.text('USDA zones 5–6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editor fits a landscape screen with the keyboard', (
    tester,
  ) async {
    final storage = MemoryStorage(_saved(3, const {}));
    await _pump(tester, storage);
    await tester.tap(find.textContaining('A rather long'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(640, 360);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('en'), Locale('ko')]) {
    testWidgets('no overflow on a small screen ($locale)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
        tester,
        MemoryStorage(
          _saved(4, {
            (column: 0, row: 0): 'tomato',
            (column: 1, row: 0): 'potato',
            (column: 0, row: 1): 'basil',
          }),
        ),
        locale: locale,
      );
      final icons = [Icons.eco_outlined, Icons.calendar_month_outlined];
      for (final icon in icons) {
        await tester.tap(find.byIcon(icon));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.grid_on));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('A rather long'));
      await tester.pumpAndSettle();
      await _tapCell(tester, 0, 0);
      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
