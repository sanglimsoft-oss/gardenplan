import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

import '../../core/l10n.dart';
import '../../data/catalog.dart';
import '../../data/providers.dart';

/// Adds a crop, or edits the custom crop [cropId].
class CropFormPage extends ConsumerStatefulWidget {
  const CropFormPage(this.cropId, {super.key});

  final String? cropId;

  @override
  ConsumerState<CropFormPage> createState() => _CropFormPageState();
}

class _CropFormPageState extends ConsumerState<CropFormPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _spacing = TextEditingController();
  var _sun = Sun.full;
  final _months = <Activity, ({int? from, int? to})>{};
  var _good = <String>{};
  var _bad = <String>{};
  late final Library _library = ref.read(libraryProvider).requireValue;

  double get _unit => _library.data.inches ? 2.54 : 1;

  @override
  void initState() {
    super.initState();
    final id = widget.cropId;
    final crop = id == null ? null : _library.catalog[id];
    if (crop == null) {
      _spacing.text = (30 / _unit).round().toString();
      return;
    }
    _name.text = crop.name;
    _spacing.text = (crop.spacingCm / _unit).toStringAsFixed(1);
    _sun = _library.sunOf(crop.id);
    final calendar =
        crop.calendar[_library.data.zoneId] ?? crop.calendar.values.firstOrNull;
    for (final activity in Activity.values) {
      final range = calendar?.rangesOf(activity).firstOrNull;
      if (range != null) _months[activity] = (from: range.from, to: range.to);
    }
    _good = {...crop.companions};
    _bad = {...crop.antagonists};
  }

  @override
  void dispose() {
    _name.dispose();
    _spacing.dispose();
    super.dispose();
  }

  double? get _spacingValue {
    final value = double.tryParse(_spacing.text.trim().replaceAll(',', '.'));
    return value == null || !value.isFinite || value <= 0 || value > 1000
        ? null
        : value;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final notifier = ref.read(appDataProvider.notifier);
    List<MonthRange> range(Activity activity) {
      final m = _months[activity];
      final from = m?.from ?? m?.to;
      return from == null ? const [] : [MonthRange(from, m?.to ?? from)];
    }

    // The months are what the user does where they garden, so every zone
    // shows the same ones.
    final calendar = CropCalendar(
      sow: range(Activity.sow),
      transplant: range(Activity.transplant),
      harvest: range(Activity.harvest),
    );
    final crop = Crop(
      id: widget.cropId ?? notifier.newId('custom'),
      name: _name.text.trim(),
      spacingCm: _spacingValue! * _unit,
      companions: _good,
      antagonists: _bad,
      calendar: {for (final z in _library.catalog.zones) z.id: calendar},
    );
    Navigator.pop(context);
    await notifier.putCustomCrop(crop, _sun);
  }

  Widget _month(Activity activity, {required bool from}) {
    final current = _months[activity];
    return DropdownButtonFormField<int?>(
      initialValue: from ? current?.from : current?.to,
      isExpanded: true,
      decoration: InputDecoration(
        labelText:
            '${context.activityName(activity)} ${from ? context.tr('from', '시작') : context.tr('to', '끝')}',
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('—')),
        for (var m = 1; m <= 12; m++)
          DropdownMenuItem(value: m, child: Text(context.monthName(m))),
      ],
      onChanged: (value) {
        final old = _months[activity];
        _months[activity] = from
            ? (from: value, to: old?.to)
            : (from: old?.from, to: value);
      },
    );
  }

  Widget _neighbors(String title, Set<String> selected, Set<String> other) {
    final korean = context.korean;
    return ExpansionTile(
      title: Text('$title (${selected.length})'),
      children: [
        for (final crop in _library.catalog.crops)
          if (crop.id != widget.cropId)
            CheckboxListTile(
              dense: true,
              title: Text(_library.cropName(crop.id, korean: korean)),
              value: selected.contains(crop.id),
              onChanged: (value) => setState(() {
                if (value ?? false) {
                  selected.add(crop.id);
                  other.remove(crop.id);
                } else {
                  selected.remove(crop.id);
                }
              }),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = _library.data.inches ? 'in' : 'cm';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.cropId == null
              ? context.tr('Add my crop', '내 작물 추가')
              : context.tr('Edit crop', '작물 수정'),
        ),
        actions: [
          TextButton(onPressed: _save, child: Text(context.tr('Save', '저장'))),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('cropName'),
                  controller: _name,
                  maxLength: 30,
                  decoration: InputDecoration(
                    labelText: context.tr('Name', '이름'),
                  ),
                  validator: (text) => (text ?? '').trim().isEmpty
                      ? context.tr('Enter a name', '이름을 입력하세요')
                      : null,
                ),
                TextFormField(
                  controller: _spacing,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: '${context.tr('Spacing', '간격')} ($unit)',
                  ),
                  validator: (_) => _spacingValue == null
                      ? context.tr('Enter a number above 0', '0보다 큰 수를 입력하세요')
                      : null,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Grows in part shade', '반음지에서도 자람')),
                  value: _sun == Sun.partial,
                  onChanged: (v) =>
                      setState(() => _sun = v ? Sun.partial : Sun.full),
                ),
                for (final activity in Activity.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(child: _month(activity, from: true)),
                        const SizedBox(width: 12),
                        Expanded(child: _month(activity, from: false)),
                      ],
                    ),
                  ),
                _neighbors(context.tr('Good neighbors', '좋은 이웃'), _good, _bad),
                _neighbors(context.tr('Bad neighbors', '나쁜 이웃'), _bad, _good),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
