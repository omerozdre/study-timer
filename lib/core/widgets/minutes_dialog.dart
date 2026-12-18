import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

Future<int?> editMinutes(
  BuildContext context, {
  required String title,
  required int initial,
  required int max,
}) => showDialog<int>(
  context: context,
  builder: (_) => _MinutesDialog(title: title, initial: initial, max: max),
);

class _MinutesDialog extends StatefulWidget {
  const _MinutesDialog({
    required this.title,
    required this.initial,
    required this.max,
  });

  final String title;
  final int initial;
  final int max;

  @override
  State<_MinutesDialog> createState() => _MinutesDialogState();
}

class _MinutesDialogState extends State<_MinutesDialog> {
  late final _controller = TextEditingController(text: '${widget.initial}');
  bool _invalid = false;

  void _submit() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value < 1 || value > widget.max) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: context.l10n.minuteLabel,
        errorText: _invalid ? context.l10n.minuteRangeError(widget.max) : null,
      ),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(onPressed: _submit, child: Text(context.l10n.save)),
    ],
  );
}
