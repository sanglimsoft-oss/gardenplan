import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

import 'app_data.dart';
import 'catalog.dart';
import 'storage.dart';

final storageProvider = Provider<Storage>((ref) => FileStorage());

final baseCatalogProvider = FutureProvider<BaseCatalog>(
  (ref) async =>
      BaseCatalog.parse(await rootBundle.loadString('assets/crops.json')),
);

/// Set when the latest save did not reach the disk.
final saveFailedProvider = NotifierProvider<SaveFailed, bool>(SaveFailed.new);

class SaveFailed extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final appDataProvider = AsyncNotifierProvider<AppDataNotifier, AppData>(
  AppDataNotifier.new,
);

class AppDataNotifier extends AsyncNotifier<AppData> {
  var _lastId = 0;

  @override
  Future<AppData> build() async {
    final storage = ref.watch(storageProvider);
    final base = await ref.watch(baseCatalogProvider.future);
    try {
      final source = await storage.read();
      if (source != null) {
        return AppData.decode(source).sanitized(base.catalog);
      }
    } catch (_) {
      // Also covers a file that is not valid text.
      await storage.quarantine();
    }
    final korean = PlatformDispatcher.instance.locale.languageCode == 'ko';
    return AppData(zoneId: korean ? 'kr-central' : 'usda-5-6');
  }

  AppData get _data => state.requireValue;

  String newId(String prefix) {
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastId = now > _lastId ? now : _lastId + 1;
    return '${prefix}_$_lastId';
  }

  Future<void> _update(AppData data) async {
    state = AsyncData(data);
    final failed = ref.read(saveFailedProvider.notifier);
    try {
      await ref.read(storageProvider).write(data.encode());
      failed.set(false);
    } catch (_) {
      failed.set(true);
    }
  }

  String addGarden(String name, int columns, int rows) {
    final id = newId('garden');
    final bed = GardenBed(columns: columns, rows: rows);
    _update(
      _data.copyWith(
        gardens: [
          ..._data.gardens,
          Garden(id: id, name: name, bed: bed),
        ],
      ),
    );
    return id;
  }

  Future<void> putGarden(Garden garden) => _update(
    _data.copyWith(
      gardens: [for (final g in _data.gardens) g.id == garden.id ? garden : g],
    ),
  );

  Future<void> removeGarden(String id) => _update(
    _data.copyWith(
      gardens: [
        for (final g in _data.gardens)
          if (g.id != id) g,
      ],
    ),
  );

  /// Adds [crop], or replaces the custom crop with the same id.
  Future<void> putCustomCrop(Crop crop, Sun sun) {
    final exists = _data.custom.any((c) => c.id == crop.id);
    return _update(
      _data.copyWith(
        custom: [
          for (final c in _data.custom) c.id == crop.id ? crop : c,
          if (!exists) crop,
        ],
        customSun: {..._data.customSun, crop.id: sun},
      ),
    );
  }

  /// Deletes a custom crop, its plantings and references to it.
  Future<void> removeCustomCrop(String id) => _update(
    _data.copyWith(
      custom: [
        for (final c in _data.custom)
          if (c.id != id)
            c.copyWith(
              companions: {...c.companions}..remove(id),
              antagonists: {...c.antagonists}..remove(id),
            ),
      ],
      customSun: {..._data.customSun}..remove(id),
      gardens: [
        for (final g in _data.gardens)
          g.copyWith(
            bed: g.bed.copyWith(
              cells: {
                for (final e in g.bed.cells.entries)
                  if (e.value != id) e.key: e.value,
              },
            ),
          ),
      ],
    ),
  );

  Future<void> setZone(String zoneId) =>
      _update(_data.copyWith(zoneId: zoneId));

  Future<void> setInches(bool inches) =>
      _update(_data.copyWith(inches: inches));
}

/// The data and the crops (bundled and custom) a screen needs.
class Library {
  Library(this.base, this.data)
    : catalog = base.catalog.withCustomCrops(CustomCrops(data.custom));

  final BaseCatalog base;
  final AppData data;
  final CropCatalog catalog;

  String cropName(String id, {required bool korean}) =>
      (korean ? base.koreanNames[id] : null) ?? catalog[id]?.name ?? id;

  Sun sunOf(String id) => base.sun[id] ?? data.customSun[id] ?? Sun.full;

  bool isCustom(String id) => data.custom.any((c) => c.id == id);

  /// Crops whose English or Korean name contains [query].
  List<Crop> search(String query) {
    final q = query.trim().toLowerCase();
    return [
      for (final crop in catalog.crops)
        if (q.isEmpty ||
            crop.name.toLowerCase().contains(q) ||
            (base.koreanNames[crop.id]?.contains(q) ?? false))
          crop,
    ];
  }
}

final libraryProvider = Provider<AsyncValue<Library>>((ref) {
  final base = ref.watch(baseCatalogProvider);
  final data = ref.watch(appDataProvider);
  final error = base.error ?? data.error;
  if (error != null) return AsyncError(error, StackTrace.current);
  final b = base.value;
  final d = data.value;
  if (b == null || d == null) return const AsyncLoading();
  return AsyncData(Library(b, d));
});
