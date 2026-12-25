import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_info.dart';
import '../../core/l10n.dart';
import '../../data/providers.dart';
import '../calendar/calendar_tab.dart';
import '../crops/crops_tab.dart';
import '../gardens/garden_dialog.dart';
import '../gardens/gardens_tab.dart';
import '../settings/settings_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(AppInfo.nameEn, AppInfo.nameKo)),
        actions: [
          IconButton(
            tooltip: context.tr('Settings', '설정'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: library.when(
        data: (lib) => IndexedStack(
          index: _tab,
          children: [GardensTab(lib), CropsTab(lib), CalendarTab(lib)],
        ),
        error: (_, _) => Center(
          child: Text(
            context.tr('Could not load your data.', '자료를 불러오지 못했습니다.'),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: !library.hasValue
          ? null
          : switch (_tab) {
              0 => FloatingActionButton.extended(
                onPressed: () => createGarden(context, ref),
                icon: const Icon(Icons.add),
                label: Text(context.tr('New bed', '새 텃밭')),
              ),
              1 => FloatingActionButton.extended(
                onPressed: () => openCropForm(context),
                icon: const Icon(Icons.add),
                label: Text(context.tr('My crop', '내 작물')),
              ),
              _ => null,
            },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_on),
            label: context.tr('Beds', '텃밭'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.eco_outlined),
            label: context.tr('Crops', '작물'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            label: context.tr('Calendar', '파종표'),
          ),
        ],
      ),
    );
  }
}
