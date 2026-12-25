import 'package:gardenplan_core/gardenplan_core.dart';
import 'package:test/test.dart';

void main() {
  test('range across the new year', () {
    final range = MonthRange(11, 2);
    expect(range.wrapsYear, isTrue);
    expect(range.months, [11, 12, 1, 2]);
    expect(range.contains(1), isTrue);
    expect(range.contains(3), isFalse);
    expect(range.contains(10), isFalse);
  });

  test('single month, whole year and shifting', () {
    expect(MonthRange(5, 5).months, [5]);
    expect(MonthRange(1, 12).length, 12);
    expect(MonthRange(6, 5).length, 12);
    expect(MonthRange(9, 11).shift(6), MonthRange(3, 5));
    expect(shiftMonth(1, -1), 12);
  });

  test('rejects bad months', () {
    expect(() => MonthRange(0, 3), throwsRangeError);
    expect(() => MonthRange(1, 3).contains(13), throwsRangeError);
    expect(
      () => MonthRange.fromJson({'from': 1, 'to': 13}),
      throwsFormatException,
    );
    expect(() => MonthRange.fromJson({'from': '1'}), throwsFormatException);
  });
}
