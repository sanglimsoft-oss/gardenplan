import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';

import '../../core/app_info.dart';
import '../../core/l10n.dart';
import '../../data/providers.dart';
import '../calendar/calendar_tab.dart';
import '../crops/crops_tab.dart';
import '../gardens/editor_page.dart';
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
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (library.value case final lib? when _tab != 2) _dock(context, lib),
          NavigationBar(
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
        ],
      ),
    );
  }

  Widget _dock(BuildContext context, Library library) {
    final beds = _tab == 0;
    final title = beds
        ? context.tr('New bed', '새 텃밭')
        : context.tr('My crop', '내 작물');
    void create() => beds ? createGarden(context, ref) : openCropForm(context);
    final last = beds ? library.data.gardens.lastOrNull : null;
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: ActionDock(
        action: ActionDot(icon: Icons.add, tooltip: title, onPressed: create),
        title: title,
        caption: beds
            ? context.tr(
                'Beds: ${library.data.gardens.length}',
                '텃밭 ${library.data.gardens.length}개',
              )
            : context.tr('Add your own', '직접 추가'),
        onTap: create,
        trailing: last == null
            ? null
            : IconButton(
                tooltip: context.tr('Open newest bed', '이어 하기'),
                icon: const Icon(Icons.history),
                onPressed: () => openEditor(context, last.id),
              ),
      ),
    );
  }
}
