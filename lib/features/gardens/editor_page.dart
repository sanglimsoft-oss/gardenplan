import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gardenplan_core/gardenplan_core.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n.dart';
import '../../data/app_data.dart';
import '../../data/providers.dart';
import '../crops/crops_tab.dart';
import 'bed_painter.dart';
import 'garden_dialog.dart';

Future<void> openEditor(BuildContext context, String gardenId) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => EditorPage(gardenId)));

/// The eraser tool; no crop has an empty id.
const _eraser = '';

class EditorPage extends ConsumerStatefulWidget {
  const EditorPage(this.gardenId, {super.key});

  final String gardenId;

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> {
  /// Null inspects cells, [_eraser] empties them, otherwise a crop id.
  String? _tool;
  CellPos? _focus;
  var _query = '';

  void _tap(Offset at, Garden garden) {
    final pos = (
      column: (at.dx / cellExtent).floor(),
      row: (at.dy / cellExtent).floor(),
    );
    if (!garden.bed.contains(pos)) return;
    setState(() => _focus = pos);
    final tool = _tool;
    if (tool == null || garden.bed.cells[pos] == tool) return;
    if (tool == _eraser && garden.bed.cells[pos] == null) return;
    final bed = tool == _eraser
        ? garden.bed.remove(pos)
        : garden.bed.place(pos, tool);
    ref.read(appDataProvider.notifier).putGarden(garden.copyWith(bed: bed));
  }

  Future<void> _edit(Garden garden) async {
    final form = await showGardenDialog(
      context,
      title: context.tr('Name and size', '이름·크기'),
      initial: (
        name: garden.name,
        columns: garden.bed.columns,
        rows: garden.bed.rows,
      ),
    );
    if (form == null || !mounted) return;
    final plan = garden.bed.planResize(columns: form.columns, rows: form.rows);
    if (plan.lost.isNotEmpty) {
      final ok = await confirm(
        context,
        title: context.tr('Shrink the bed?', '텃밭을 줄일까요?'),
        message: context.tr(
          'Crops in ${plan.lost.length} cells are outside the new size and will be removed.',
          '새 크기를 벗어나는 ${plan.lost.length}칸의 작물이 지워집니다.',
        ),
        action: context.tr('Shrink', '줄이기'),
      );
      if (!ok || !mounted) return;
    }
    setState(() => _focus = null);
    await ref
        .read(appDataProvider.notifier)
        .putGarden(garden.copyWith(name: form.name, bed: plan.result));
  }

  Future<void> _share(Garden garden, BedPainter painter) async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.tr('Could not export.', '내보내지 못했습니다.');
    try {
      final bytes = await renderBedPng(title: garden.name, painter: painter);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(Uint8List.fromList(bytes), mimeType: 'image/png'),
          ],
          fileNameOverrides: const ['garden-bed.png'],
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider).value;
    final garden = library?.data.garden(widget.gardenId);
    if (library == null || garden == null) return const Scaffold();
    // The selected crop may have been deleted on its detail page.
    final tool = _tool;
    if (tool != null && tool != _eraser && library.catalog[tool] == null) {
      _tool = null;
    }
    final korean = context.korean;
    final pairs = neighborPairs(garden.bed, library.catalog);
    final painter = BedPainter(
      bed: garden.bed,
      pairs: pairs,
      labels: {
        for (final id in garden.bed.cells.values.toSet())
          id: library.cropName(id, korean: korean),
      },
      scheme: Theme.of(context).colorScheme,
      highlight: _focus,
    );
    final info = _info(library, garden, pairs);
    final crop = info.crop;
    return Scaffold(
      appBar: AppBar(
        title: Text(garden.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: context.tr('Name and size', '이름·크기'),
            icon: const Icon(Icons.aspect_ratio),
            onPressed: () => _edit(garden),
          ),
          IconButton(
            tooltip: context.tr('Export PNG', 'PNG 내보내기'),
            icon: const Icon(Icons.ios_share),
            onPressed: () => _share(garden, painter.withoutHighlight()),
          ),
        ],
      ),
      bottomNavigationBar: ActionDock(
        action: ActionDot(
          icon: Icons.info_outline,
          tooltip: context.tr('Crop details', '작물 상세'),
          onPressed: crop == null ? null : () => openCrop(context, crop),
        ),
        title: info.title,
        caption: info.caption,
        onTap: crop == null ? null : () => openCrop(context, crop),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              Expanded(
                child: ClipRect(
                  child: InteractiveViewer(
                    constrained: false,
                    minScale: 0.25,
                    maxScale: 3,
                    boundaryMargin: const EdgeInsets.all(160),
                    child: Padding(
                      padding: const EdgeInsets.all(SlGap.m),
                      child: GestureDetector(
                        onTapUp: (d) => _tap(d.localPosition, garden),
                        // Panning and zooming move the picture without
                        // painting it again.
                        child: RepaintBoundary(
                          child: CustomPaint(
                            key: const Key('bed'),
                            size: BedPainter.sizeOf(garden.bed),
                            painter: painter,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Scrolls when the keyboard leaves too little height, keeping
              // the search field and crops in view.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                child: SingleChildScrollView(
                  reverse: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1),
                      if (info.detail != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            SlGap.m,
                            SlGap.s,
                            SlGap.m,
                            0,
                          ),
                          child: Text(
                            info.detail!,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      _drawer(library),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// What the focused cell or selected crop needs, and how it gets along.
  ({String? crop, String title, String caption, String? detail}) _info(
    Library library,
    Garden garden,
    List<NeighborPair> pairs,
  ) {
    final korean = context.korean;
    final focus = _focus;
    final inCell = focus == null ? null : garden.bed.cells[focus];
    final tool = _tool;
    final id = inCell ?? (tool == null || tool == _eraser ? null : tool);
    final crop = id == null ? null : library.catalog[id];
    final good = <String>{};
    final bad = <String>{};
    for (final pair in pairs) {
      if (inCell == null) break;
      final other = pair.first == focus
          ? pair.secondCrop
          : pair.second == focus
          ? pair.firstCrop
          : null;
      if (other == null) continue;
      (pair.relation == Compatibility.good ? good : bad).add(
        library.cropName(other, korean: korean),
      );
    }
    if (crop == null) {
      final goodCount = pairs
          .where((p) => p.relation == Compatibility.good)
          .length;
      return (
        crop: null,
        title: context.tr('Pick a crop, tap a cell', '작물을 고르고 칸을 누르세요'),
        caption: context.tr(
          'Good neighbors $goodCount · Bad ${pairs.length - goodCount} (reference only)',
          '좋은 이웃 $goodCount · 나쁜 이웃 ${pairs.length - goodCount} (참고용)',
        ),
        detail: null,
      );
    }
    final calendar = crop.calendar[library.data.zoneId];
    final when = [
      for (final activity in Activity.values)
        if (calendar != null && calendar.rangesOf(activity).isNotEmpty)
          '${context.activityName(activity)} ${context.ranges(calendar.rangesOf(activity))}',
    ].join(' · ');
    final side = garden.bed.cellSizeCm;
    final count = plantsPerCell(cellSizeCm: side, spacingCm: crop.spacingCm);
    final cells = cellsPerPlant(cellSizeCm: side, spacingCm: crop.spacingCm);
    final size = formatLength(side, inches: library.data.inches);
    final fit = count > 0
        ? context.tr('$count per $size cell', '$size 칸에 $count포기')
        : context.tr('1 plant needs $cells cells', '1포기에 $cells칸 필요');
    final neighbors = [
      if (bad.isNotEmpty) '× ${context.tr('Bad', '나쁨')}: ${bad.join(', ')}',
      if (good.isNotEmpty) '+ ${context.tr('Good', '좋음')}: ${good.join(', ')}',
    ].join(' · ');
    return (
      crop: crop.id,
      title: library.cropName(crop.id, korean: korean),
      caption: neighbors.isEmpty ? fit : neighbors,
      detail: [
        when.isEmpty ? context.tr('No dates', '시기 정보 없음') : when,
        if (neighbors.isNotEmpty) ...[neighbors, fit],
      ].join(' · '),
    );
  }

  Widget _drawer(Library library) {
    final height = 60 + MediaQuery.textScalerOf(context).scale(28);
    Widget tile(String id, IconData icon, String label) => Padding(
      padding: const EdgeInsetsDirectional.only(end: SlGap.s),
      child: SizedBox(
        width: 104,
        height: height,
        child: SlTile(
          icon: icon,
          label: label,
          selected: _tool == id,
          onTap: () => setState(() {
            _tool = _tool == id ? null : id;
            _focus = null;
          }),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(SlGap.m, SlGap.s, SlGap.m, 0),
          child: TextField(
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              hintText: context.tr('Search crops', '작물 검색'),
            ),
            onChanged: (text) => setState(() => _query = text),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(SlGap.m, SlGap.s, SlGap.s, 0),
          child: Row(
            children: [
              tile(
                _eraser,
                Icons.cleaning_services_outlined,
                context.tr('Eraser', '지우개'),
              ),
              for (final crop in library.search(_query))
                tile(
                  crop.id,
                  Icons.eco_outlined,
                  library.cropName(crop.id, korean: context.korean),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
