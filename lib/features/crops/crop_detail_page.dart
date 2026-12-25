import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

import '../../core/l10n.dart';
import '../../data/catalog.dart';
import '../../data/providers.dart';
import '../gardens/garden_dialog.dart';
import 'crops_tab.dart';

class CropDetailPage extends ConsumerWidget {
  const CropDetailPage(this.cropId, {super.key});

  final String cropId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).value;
    final crop = library?.catalog[cropId];
    if (library == null || crop == null) return const Scaffold();
    final korean = context.korean;
    final calendar = crop.calendar[library.data.zoneId];
    String neighbors(Compatibility wanted) {
      final names = [
        for (final other in library.catalog.crops)
          if (compatibility(library.catalog, crop.id, other.id) == wanted)
            library.cropName(other.id, korean: korean),
      ];
      return names.isEmpty ? '—' : names.join(', ');
    }

    Widget row(String title, String value) =>
        ListTile(title: Text(title), subtitle: Text(value));

    return Scaffold(
      appBar: AppBar(
        title: Text(library.cropName(crop.id, korean: korean)),
        actions: [
          if (library.isCustom(crop.id)) ...[
            IconButton(
              tooltip: context.tr('Edit', '수정'),
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => openCropForm(context, crop.id),
            ),
            IconButton(
              tooltip: context.tr('Delete', '삭제'),
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirm(
                  context,
                  title: context.tr('Delete this crop?', '작물을 삭제할까요?'),
                  message: context.tr(
                    'It is also removed from every bed.',
                    '모든 텃밭에서도 지워집니다.',
                  ),
                  action: context.tr('Delete', '삭제'),
                );
                if (!ok || !context.mounted) return;
                Navigator.pop(context);
                await ref
                    .read(appDataProvider.notifier)
                    .removeCustomCrop(crop.id);
              },
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: ListView(
          children: [
            row(context.tr('Family', '과'), context.familyName(crop.family)),
            row(
              context.tr('Spacing', '간격'),
              formatLength(crop.spacingCm, inches: library.data.inches),
            ),
            row(
              context.tr('Sun', '햇빛'),
              library.sunOf(crop.id) == Sun.full
                  ? context.tr('Full sun', '양지 (하루 종일 햇빛)')
                  : context.tr('Sun or part shade', '양지·반음지'),
            ),
            for (final activity in Activity.values)
              row(
                '${context.activityName(activity)} · ${context.zoneName(library.data.zoneId)}',
                context.ranges(calendar?.rangesOf(activity) ?? const []),
              ),
            row(
              context.tr('Good neighbors', '좋은 이웃'),
              neighbors(Compatibility.good),
            ),
            row(
              context.tr('Bad neighbors', '나쁜 이웃'),
              neighbors(Compatibility.bad),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                context.tr(
                  'Reference only. Dates and neighbor effects vary with weather, variety and place.',
                  '참고용입니다. 시기와 궁합은 날씨·품종·장소에 따라 다릅니다.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
