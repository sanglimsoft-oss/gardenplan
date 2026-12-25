import 'package:flutter/material.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

extension Tr on BuildContext {
  bool get korean => Localizations.localeOf(this).languageCode == 'ko';

  /// The English or Korean text, following the app locale.
  String tr(String en, String ko) => korean ? ko : en;

  String zoneName(String id) => switch (id) {
    'kr-central' => tr('Korea, central', '한국 중부'),
    'kr-south' => tr('Korea, south', '한국 남부'),
    'kr-jeju' => tr('Jeju', '제주'),
    'usda-3-4' => 'USDA ${tr('zones 3–4', '3–4구역')}',
    'usda-5-6' => 'USDA ${tr('zones 5–6', '5–6구역')}',
    'usda-7-8' => 'USDA ${tr('zones 7–8', '7–8구역')}',
    'usda-9-10' => 'USDA ${tr('zones 9–10', '9–10구역')}',
    _ => id,
  };

  String monthName(int month) => korean
      ? '$month월'
      : const [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
        ][month - 1];

  String activityName(Activity activity) => switch (activity) {
    Activity.sow => tr('Sow', '파종'),
    Activity.transplant => tr('Transplant', '모종 심기'),
    Activity.harvest => tr('Harvest', '수확'),
  };

  /// "Mar–Apr, Aug" or a dash when there is nothing.
  String ranges(List<MonthRange> list) => list.isEmpty
      ? '—'
      : [
          for (final r in list)
            r.from == r.to
                ? monthName(r.from)
                : '${monthName(r.from)}–${monthName(r.to)}',
        ].join(', ');

  String familyName(String? family) {
    const names = {
      'nightshade': ('Nightshade', '가지과'),
      'bindweed': ('Morning glory', '메꽃과'),
      'gourd': ('Gourd', '박과'),
      'legume': ('Legume', '콩과'),
      'grass': ('Grass', '벼과'),
      'brassica': ('Brassica', '십자화과'),
      'daisy': ('Daisy', '국화과'),
      'amaranth': ('Amaranth', '비름과'),
      'umbel': ('Carrot', '미나리과'),
      'allium': ('Allium', '부추·파류'),
      'mint': ('Mint', '꿀풀과'),
      'nasturtium': ('Nasturtium', '한련과'),
      'rose': ('Rose', '장미과'),
      'asparagus': ('Asparagus', '비짜루과'),
      'mallow': ('Mallow', '아욱과'),
      'ginger': ('Ginger', '생강과'),
      'arum': ('Arum', '천남성과'),
      'knotweed': ('Knotweed', '마디풀과'),
    };
    final name = names[family];
    if (name == null) return family ?? tr('Unknown', '미지정');
    return tr(name.$1, name.$2);
  }
}

/// A length stored in centimetres, shown in the chosen unit.
String formatLength(double cm, {required bool inches}) =>
    inches ? '${_number(cm / 2.54)} in' : '${_number(cm)} cm';

String _number(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}
