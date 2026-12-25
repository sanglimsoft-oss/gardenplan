import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../data/providers.dart';

/// Shows the chosen climate zone and lets the user change it.
class ZoneTile extends ConsumerWidget {
  const ZoneTile(this.library, {super.key});

  final Library library;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    title: Text(context.tr('Climate zone', '기후대')),
    subtitle: Text(context.zoneName(library.data.zoneId)),
    trailing: const Icon(Icons.expand_more),
    onTap: () async {
      final picked = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(context.tr('Climate zone', '기후대')),
          children: [
            for (final zone in library.catalog.zones)
              ListTile(
                title: Text(context.zoneName(zone.id)),
                selected: zone.id == library.data.zoneId,
                onTap: () => Navigator.pop(context, zone.id),
              ),
          ],
        ),
      );
      if (picked != null) {
        await ref.read(appDataProvider.notifier).setZone(picked);
      }
    },
  );
}
