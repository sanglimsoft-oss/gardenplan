import 'json.dart';

/// Which half of the world the garden is in.
enum Hemisphere {
  /// Months are used as written in the crop data.
  north,

  /// Months are moved by half a year.
  south,
}

/// Moves [month] (1–12) by [by] months, wrapping around the year.
int shiftMonth(int month, int by) {
  checkMonth(month);
  return (month - 1 + by) % 12 + 1;
}

/// Throws a [RangeError] unless [month] is 1–12.
void checkMonth(int month) => RangeError.checkValueInInterval(month, 1, 12);

/// An inclusive run of months that may cross the new year.
class MonthRange {
  /// Months [from] through [to]; `MonthRange(11, 2)` is November to February.
  MonthRange(this.from, this.to) {
    checkMonth(from);
    checkMonth(to);
  }

  /// Reads a range written by [toJson].
  factory MonthRange.fromJson(Map<String, Object?> json) {
    final from = read<int>(json, 'from');
    final to = read<int>(json, 'to');
    if (from < 1 || from > 12 || to < 1 || to > 12) {
      throw const FormatException('month must be 1-12');
    }
    return MonthRange(from, to);
  }

  /// First month.
  final int from;

  /// Last month.
  final int to;

  /// Whether the range runs past December.
  bool get wrapsYear => from > to;

  /// Number of months covered, 1–12.
  int get length => (to - from) % 12 + 1;

  /// The covered months in order, starting at [from].
  List<int> get months =>
      List.unmodifiable([for (var i = 0; i < length; i++) shiftMonth(from, i)]);

  /// Whether [month] falls inside the range.
  bool contains(int month) {
    checkMonth(month);
    return (month - from) % 12 < length;
  }

  /// The same range moved by [by] months.
  MonthRange shift(int by) =>
      MonthRange(shiftMonth(from, by), shiftMonth(to, by));

  /// A copy with some fields replaced.
  MonthRange copyWith({int? from, int? to}) =>
      MonthRange(from ?? this.from, to ?? this.to);

  /// Returns a JSON-ready map.
  Map<String, Object?> toJson() => {'from': from, 'to': to};

  @override
  bool operator ==(Object other) =>
      other is MonthRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'MonthRange($from, $to)';
}
