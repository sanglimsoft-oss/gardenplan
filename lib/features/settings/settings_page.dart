import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';

import '../../core/app_info.dart';
import '../../data/providers.dart';
import 'zone_picker.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).value;
    final korean = Localizations.localeOf(context).languageCode == 'ko';
    String t(String en, String ko) => korean ? ko : en;
    final name = t(AppInfo.nameEn, AppInfo.nameKo);
    return Scaffold(
      appBar: AppBar(title: Text(t('Settings', '설정'))),
      body: ListView(
        children: [
          if (library != null) ...[
            ZoneTile(library),
            SwitchListTile(
              title: Text(t('Show inches', 'inch 단위로 보기')),
              subtitle: Text(t('Off: centimetres', '끄면 cm')),
              value: library.data.inches,
              onChanged: ref.read(appDataProvider.notifier).setInches,
            ),
            const Divider(),
          ],
          AboutTiles(
            appName: name,
            sourceUrl: AppInfo.sourceUrl,
            organizationUrl: AppInfo.organizationUrl,
            supportEmail: AppInfo.supportEmail,
          ),
        ],
      ),
    );
  }
}
