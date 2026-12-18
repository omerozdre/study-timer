import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_panel.dart';
import '../../../core/widgets/responsive_body.dart';
import '../../../l10n/l10n.dart';
import '../../study/viewmodels/study_view_model.dart';
import 'widgets/lesson_dialog.dart';

enum _LessonAction { edit, remove }

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  Future<void> _confirmRemoval(BuildContext context, int lessonId) async {
    final study = context.read<StudyViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        return AlertDialog(
          scrollable: true,
          title: Text(l10n.removeLesson),
          content: Text(l10n.removeLessonConfirmation),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.removeFromList),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await study.removeLesson(lessonId);
    } catch (error) {
      debugPrint('Lesson removal failed: $error');
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.lessonRemoveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myLessons)),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (study.lessons.isEmpty)
              EmptyPanel(Icons.menu_book_outlined, context.l10n.emptyLessons),
            for (final lesson in study.lessons)
              Card(
                child: ListTile(
                  leading: Icon(
                    lesson.archived
                        ? Icons.archive_outlined
                        : Icons.book_outlined,
                  ),
                  title: Text(lesson.name),
                  subtitle: lesson.archived
                      ? Text(context.l10n.archived)
                      : null,
                  trailing: PopupMenuButton<_LessonAction>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                    position: PopupMenuPosition.under,
                    constraints: const BoxConstraints(
                      minWidth: 196,
                      maxWidth: 252,
                    ),
                    menuPadding: const EdgeInsets.symmetric(vertical: 6),
                    clipBehavior: Clip.antiAlias,
                    onSelected: (action) async {
                      if (action == _LessonAction.edit) {
                        await editLesson(context, lesson: lesson);
                      } else {
                        await _confirmRemoval(context, lesson.id);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _LessonAction.edit,
                        child: _LessonActionLabel(
                          icon: Icons.edit_outlined,
                          label: context.l10n.edit,
                        ),
                      ),
                      PopupMenuItem(
                        value: _LessonAction.remove,
                        child: _LessonActionLabel(
                          icon: Icons.remove_circle_outline,
                          label: context.l10n.removeFromList,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => editLesson(context),
              icon: const Icon(Icons.add),
              label: Text(context.l10n.addLesson),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonActionLabel extends StatelessWidget {
  const _LessonActionLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Icon(icon, size: 18, color: colors.onPrimaryContainer),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}
