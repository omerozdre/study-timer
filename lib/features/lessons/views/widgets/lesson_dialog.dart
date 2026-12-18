import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/l10n.dart';
import '../../../study/models/study_records.dart';
import '../../../study/viewmodels/study_view_model.dart';

Future<void> editLesson(BuildContext context, {Lesson? lesson}) async {
  final study = context.read<StudyViewModel>();
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _LessonDialog(initial: lesson?.name),
  );
  if (name == null) return;
  try {
    await study.saveLesson(name, id: lesson?.id);
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.lessonSaveFailed)));
  }
}

class _LessonDialog extends StatefulWidget {
  const _LessonDialog({this.initial});

  final String? initial;

  @override
  State<_LessonDialog> createState() => _LessonDialogState();
}

class _LessonDialogState extends State<_LessonDialog> {
  static const _nameMaxLength = 45;

  late final _controller = TextEditingController(text: widget.initial);
  bool _invalid = false;

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _invalid = true);
    } else {
      Navigator.pop(context, name);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isAdding = widget.initial == null;
    final title = isAdding ? l10n.addLesson : l10n.editLesson;
    final materialL10n = MaterialLocalizations.of(context);
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    const buttonSize = Size(0, 44);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 10, vertical: 8);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      constraints: const BoxConstraints(maxWidth: 380),
      backgroundColor: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primaryContainer,
                    colors.surfaceContainerHigh,
                    colors.surfaceContainer,
                  ],
                ),
                border: Border(
                  bottom: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Icon(
                      isAdding ? Icons.menu_book_rounded : Icons.edit_outlined,
                      color: colors.onPrimaryContainer,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      l10n.lessonName,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    label: l10n.lessonName,
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      maxLength: _nameMaxLength,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: l10n.lessonNameHint,
                        hintMaxLines: 1,
                        hintStyle: TextStyle(color: colors.onSurfaceVariant),
                        counterText: '',
                        suffixIcon: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 8,
                            end: 12,
                          ),
                          child: Center(
                            widthFactor: 1,
                            child: ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _controller,
                              builder: (context, value, child) {
                                final length = value.text.characters.length;
                                final remaining = (_nameMaxLength - length)
                                    .clamp(0, _nameMaxLength)
                                    .toInt();
                                return Text(
                                  '$length/$_nameMaxLength',
                                  semanticsLabel: materialL10n
                                      .remainingTextFieldCharacterCount(
                                        remaining,
                                      ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        errorText: _invalid ? l10n.lessonNameRequired : null,
                        errorMaxLines: 3,
                        filled: true,
                        fillColor: colors.surface,
                        isDense: true,
                        contentPadding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          12,
                          0,
                          12,
                        ),
                        border: fieldBorder,
                        enabledBorder: fieldBorder,
                        focusedBorder: fieldBorder.copyWith(
                          borderSide: BorderSide(color: colors.primary),
                        ),
                      ),
                      onChanged: (_) {
                        if (_invalid) setState(() => _invalid = false);
                      },
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.onSurfaceVariant,
                            side: BorderSide(color: colors.outlineVariant),
                            minimumSize: buttonSize,
                            padding: buttonPadding,
                          ),
                          child: Text(l10n.cancel, textAlign: TextAlign.center),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _submit,
                          style: FilledButton.styleFrom(
                            minimumSize: buttonSize,
                            padding: buttonPadding,
                          ),
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: Text(l10n.save, textAlign: TextAlign.center),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
