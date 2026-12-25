import 'dart:convert';

import 'package:gardenplan_core/gardenplan_core.dart';
import 'package:test/test.dart';

import 'fixture.dart';

void main() {
  test('round trip ignores unknown fields', () {
    final json = fixture().toJson()..['extra'] = true;
    final copy = CropCatalog.parse(jsonEncode(json));
    expect(copy.crops.map((c) => c.id), ['alpha', 'beta', 'gamma']);
    expect(copy['alpha']!.calendar['mild']!.harvest, [MonthRange(11, 2)]);
    expect(copy.zone('mild')!.name, 'Mild');
  });

  test('validate lists every kind of problem', () {
    final source = jsonEncode({
      'version': 1,
      'zones': [
        {'id': 'z', 'name': 'Z'},
        {'id': 'z', 'name': 'Again'},
      ],
      'crops': [
        {
          'id': 'a',
          'name': 'A',
          'spacingCm': 5,
          'companions': ['ghost'],
          'calendar': {'nowhere': <String, Object?>{}},
        },
        {'id': 'a', 'name': 'A2', 'spacingCm': 5},
        {
          'id': 'b',
          'name': 'B',
          'spacingCm': 5,
          'calendar': {
            'z': {
              'sow': [
                {'from': 0, 'to': 2},
              ],
            },
          },
        },
        {'id': 'c', 'name': 'C', 'spacingCm': -1},
      ],
    });
    final types = CropCatalog.validate(source).map((i) => i.type).toList();
    expect(
      types,
      unorderedEquals([
        CatalogIssueType.invalidMonth,
        CatalogIssueType.invalidEntry,
        CatalogIssueType.duplicateId,
        CatalogIssueType.duplicateId,
        CatalogIssueType.unknownCrop,
        CatalogIssueType.unknownZone,
      ]),
    );
    expect(() => CropCatalog.parse(source), throwsFormatException);
  });

  test('broken documents throw', () {
    for (final source in ['{', '[]', '{}', '{"version":2}']) {
      expect(() => CropCatalog.parse(source), throwsFormatException);
    }
    expect(
      () => CropCatalog.parse('{"version":1,"crops":{}}'),
      throwsFormatException,
    );
  });

  test('custom crops merge and survive JSON', () {
    final custom = CustomCrops([
      Crop(id: 'mine', name: 'Mine', spacingCm: 7.5, companions: {'alpha'}),
    ]);
    final restored = CustomCrops.fromJson(
      jsonDecode(jsonEncode(custom.toJson())) as Map<String, Object?>,
    );
    final merged = fixture().withCustomCrops(restored);
    expect(merged['mine']!.spacingCm, 7.5);
    expect(merged.crops.length, 4);
    expect(
      () => merged.withCustomCrops(restored),
      throwsFormatException,
    );
  });
}
