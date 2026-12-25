import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

import '../../core/l10n.dart';
import '../../data/providers.dart';
import '../crops/crops_tab.dart';
import '../settings/zone_picker.dart';

class CalendarTab extends ConsumerStatefulWidget {
  const CalendarTab(this.library, {super.key});

  final Library library;

  @override
  ConsumerState<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends ConsumerState<CalendarTab> {
  var _month = DateTime.now().month;

  /// Null shows every crop.
  String? _gardenId;

  @override
  Widget build(BuildContext context) {
    final library = widget.library;
    final gardens = library.data.gardens;
    final garden = _gardenId == null ? null : library.data.garden(_gardenId!);
    final tasks = tasksFor(
      library.catalog,
      zoneId: library.data.zoneId,
      month: _month,
      cropIds: garden?.bed.cells.values,
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ZoneTile(library),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              IconButton(
                tooltip: context.tr('Previous month', '이전 달'),
                icon: const Icon(Icons.chevron_left),
                onPressed: () =>
                    setState(() => _month = shiftMonth(_month, -1)),
              ),
              DropdownButton<int>(
                value: _month,
                items: [
                  for (var m = 1; m <= 12; m++)
                    DropdownMenuItem(
                      value: m,
                      child: Text(context.monthName(m)),
                    ),
                ],
                onChanged: (m) => setState(() => _month = m!),
              ),
              IconButton(
                tooltip: context.tr('Next month', '다음 달'),
                icon: const Icon(Icons.chevron_right),
                onPressed: () => setState(() => _month = shiftMonth(_month, 1)),
              ),
            ],
          ),
        ),
        if (gardens.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButton<String?>(
              isExpanded: true,
              value: garden?.id,
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(context.tr('All crops', '전체 작물')),
                ),
                for (final g in gardens)
                  DropdownMenuItem(
                    value: g.id,
                    child: Text(g.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) => setState(() => _gardenId = id),
            ),
          ),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              context.tr('Nothing to do this month.', '이 달에는 할 일이 없습니다.'),
              textAlign: TextAlign.center,
            ),
          ),
        for (final activity in Activity.values)
          if (tasks.any((t) => t.activity == activity)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                context.activityName(activity),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final task in tasks.where((t) => t.activity == activity))
                    ActionChip(
                      label: Text(
                        library.cropName(task.cropId, korean: context.korean),
                      ),
                      onPressed: () => openCrop(context, task.cropId),
                    ),
                ],
              ),
            ),
          ],
      ],
    );
  }
}
