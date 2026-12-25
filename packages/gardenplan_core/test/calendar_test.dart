import 'package:gardenplan_core/gardenplan_core.dart';
import 'package:test/test.dart';

import 'fixture.dart';

void main() {
  final catalog = fixture();

  test('tasks of a month', () {
    expect(tasksFor(catalog, zoneId: 'mild', month: 4), const [
      GardenTask('alpha', Activity.sow),
      GardenTask('gamma', Activity.sow),
    ]);
    expect(tasksFor(catalog, zoneId: 'mild', month: 1), const [
      GardenTask('alpha', Activity.harvest),
    ]);
    expect(tasksFor(catalog, zoneId: 'mild', month: 8), isEmpty);
  });

  test('southern hemisphere is half a year later', () {
    // Northern May transplant happens in November in the south.
    expect(
      tasksFor(
        catalog,
        zoneId: 'mild',
        month: 11,
        hemisphere: Hemisphere.south,
      ),
      const [GardenTask('gamma', Activity.transplant)],
    );
  });

  test('year plan can be limited to some crops', () {
    final plan = yearPlan(catalog, zoneId: 'mild', cropIds: ['gamma']);
    expect(plan.keys, List.generate(12, (i) => i + 1));
    expect(
      plan.entries.where((e) => e.value.isNotEmpty).map((e) => e.key),
      [4, 5, 6],
    );
  });

  test('rejects unknown zone and month', () {
    expect(
      () => tasksFor(catalog, zoneId: 'x', month: 1),
      throwsArgumentError,
    );
    expect(
      () => tasksFor(catalog, zoneId: 'mild', month: 0),
      throwsRangeError,
    );
  });
}
