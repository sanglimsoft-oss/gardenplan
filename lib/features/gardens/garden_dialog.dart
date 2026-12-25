import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../data/providers.dart';
import 'editor_page.dart';

/// Largest side offered in the app; larger beds are unreadable on a phone.
const maxSide = 30;

typedef GardenForm = ({String name, int columns, int rows});

/// Asks for the name and size of a bed. Returns null when cancelled.
Future<GardenForm?> showGardenDialog(
  BuildContext context, {
  required String title,
  required GardenForm initial,
}) => showDialog<GardenForm>(
  context: context,
  builder: (_) => _GardenDialog(title: title, initial: initial),
);

Future<void> createGarden(BuildContext context, WidgetRef ref) async {
  final count = ref.read(appDataProvider).requireValue.gardens.length;
  final form = await showGardenDialog(
    context,
    title: context.tr('New bed', '새 텃밭'),
    initial: (
      name: '${context.tr('Bed', '텃밭')} ${count + 1}',
      columns: 4,
      rows: 6,
    ),
  );
  if (form == null || !context.mounted) return;
  final id = ref
      .read(appDataProvider.notifier)
      .addGarden(form.name, form.columns, form.rows);
  await openEditor(context, id);
}

class _GardenDialog extends StatefulWidget {
  const _GardenDialog({required this.title, required this.initial});

  final String title;
  final GardenForm initial;

  @override
  State<_GardenDialog> createState() => _GardenDialogState();
}

class _GardenDialogState extends State<_GardenDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.name);
  late final _columns = TextEditingController(
    text: '${widget.initial.columns}',
  );
  late final _rows = TextEditingController(text: '${widget.initial.rows}');

  @override
  void dispose() {
    _name.dispose();
    _columns.dispose();
    _rows.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop<GardenForm>(context, (
      name: _name.text.trim(),
      columns: int.parse(_columns.text),
      rows: int.parse(_rows.text),
    ));
  }

  Widget _side(TextEditingController controller, String label) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(labelText: label, errorMaxLines: 2),
    validator: (text) {
      final value = int.tryParse(text ?? '');
      return value == null || value < 1 || value > maxSide
          ? '1–$maxSide'
          : null;
    },
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    scrollable: true,
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(labelText: context.tr('Name', '이름')),
            validator: (text) => (text ?? '').trim().isEmpty
                ? context.tr('Enter a name', '이름을 입력하세요')
                : null,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _side(_columns, context.tr('Columns', '가로 칸'))),
              const SizedBox(width: 16),
              Expanded(child: _side(_rows, context.tr('Rows', '세로 칸'))),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Cancel', '취소')),
      ),
      FilledButton(onPressed: _submit, child: Text(context.tr('OK', '확인'))),
    ],
  );
}

/// A yes/no question before something is lost.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancel', '취소')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
