import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../data/app_data.dart';
import '../../data/providers.dart';
import 'editor_page.dart';
import 'garden_dialog.dart';

class GardensTab extends ConsumerWidget {
  const GardensTab(this.library, {super.key});

  final Library library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gardens = library.data.gardens;
    if (gardens.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Text(
            context.tr(
              'No beds yet.\nMake a grid, place crops and see which neighbors get along.',
              '아직 텃밭이 없습니다.\n칸을 만들고 작물을 놓으면 이웃 궁합을 알려 줍니다.',
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: gardens.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final garden = gardens[i];
        final names = {
          for (final id in garden.bed.cells.values)
            library.cropName(id, korean: context.korean),
        };
        return ListTile(
          title: Text(garden.name),
          subtitle: Text(
            '${garden.bed.columns} × ${garden.bed.rows} · '
            '${names.isEmpty ? context.tr('empty', '비어 있음') : names.join(', ')}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => openEditor(context, garden.id),
          trailing: IconButton(
            tooltip: context.tr('Delete', '삭제'),
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref, garden),
          ),
        );
      },
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Garden garden,
  ) async {
    final ok = await confirm(
      context,
      title: context.tr('Delete bed?', '텃밭을 삭제할까요?'),
      message: garden.name,
      action: context.tr('Delete', '삭제'),
    );
    if (ok) await ref.read(appDataProvider.notifier).removeGarden(garden.id);
  }
}
