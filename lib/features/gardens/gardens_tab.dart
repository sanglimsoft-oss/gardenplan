import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sanglimsoft_design/sanglimsoft_design.dart';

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
          padding: const EdgeInsets.all(SlGap.xl),
          child: Text(
            context.tr('No beds yet.', '아직 텃밭이 없습니다.'),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(SlGap.m),
      gridDelegate: tileGrid(context, captions: true),
      itemCount: gardens.length,
      itemBuilder: (context, i) {
        final garden = gardens[i];
        final names = {
          for (final id in garden.bed.cells.values)
            library.cropName(id, korean: context.korean),
        };
        return Stack(
          fit: StackFit.expand,
          children: [
            SlTile(
              icon: Icons.yard_outlined,
              label: garden.name,
              caption:
                  '${garden.bed.columns} × ${garden.bed.rows} · '
                  '${names.isEmpty ? context.tr('empty', '비어 있음') : names.join(', ')}',
              onTap: () => openEditor(context, garden.id),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                tooltip: context.tr('Delete', '삭제'),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(context, ref, garden),
              ),
            ),
          ],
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
