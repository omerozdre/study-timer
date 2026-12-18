import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../core/widgets/minutes_dialog.dart';
import '../../../core/widgets/responsive_body.dart';
import '../../lessons/views/widgets/lesson_dialog.dart';
import '../../study/viewmodels/study_view_model.dart';
import '../models/study_duration.dart';
import '../viewmodels/timer_view_model.dart';
import 'timer_error_message.dart';

class SessionSetupScreen extends StatefulWidget {
  const SessionSetupScreen({super.key});

  @override
  State<SessionSetupScreen> createState() => _SessionSetupScreenState();
}

class _SessionSetupScreenState extends State<SessionSetupScreen> {
  int? _lessonId;
  int? _work;
  int? _break;

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerViewModel>();
    final study = context.watch<StudyViewModel>();
    final lessons = study.lessons.where((lesson) => !lesson.archived).toList();
    final selected = lessons.any((lesson) => lesson.id == _lessonId)
        ? _lessonId
        : null;
    final work = _work;
    final rest = _break;
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(context.l10n.newSession)),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              context.l10n.chooseLesson,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final lesson in lessons)
                  ChoiceChip(
                    label: Text(
                      lesson.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    selected: selected == lesson.id,
                    onSelected: (_) => setState(() => _lessonId = lesson.id),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: Text(context.l10n.addLesson),
                  onPressed: () => editLesson(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.timelapse),
                    title: Text(context.l10n.studyLabel),
                    subtitle: Text(
                      work == null
                          ? context.l10n.freeStudy
                          : context.l10n.minutesShort(work),
                    ),
                    trailing: work == null
                        ? const Icon(Icons.add)
                        : IconButton(
                            tooltip: context.l10n.removeDuration,
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _work = null),
                          ),
                    onTap: () async {
                      final result = await editMinutes(
                        context,
                        title: context.l10n.studyDuration,
                        initial: work ?? timer.settings.workMinutes,
                        max: StudyDuration.maxWorkMinutes,
                      );
                      if (mounted && result != null) {
                        setState(() => _work = result);
                      }
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.coffee_outlined),
                    title: Text(context.l10n.breakLabel),
                    subtitle: Text(
                      rest == null
                          ? context.l10n.addOptionalDuration
                          : context.l10n.minutesShort(rest),
                    ),
                    trailing: rest == null
                        ? const Icon(Icons.add)
                        : IconButton(
                            tooltip: context.l10n.removeDuration,
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _break = null),
                          ),
                    onTap: () async {
                      final result = await editMinutes(
                        context,
                        title: context.l10n.breakDuration,
                        initial: rest ?? timer.settings.breakMinutes,
                        max: StudyDuration.maxBreakMinutes,
                      );
                      if (mounted && result != null) {
                        setState(() => _break = result);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: selected == null || timer.busy
                  ? null
                  : () async {
                      await timer.start(
                        selected,
                        workMinutes: work,
                        breakMinutes: rest,
                      );
                      if (context.mounted && timer.run != null) {
                        Navigator.of(context).pop();
                      }
                    },
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(context.l10n.startStudy),
            ),
            if (timer.error case final error?)
              Text(timerErrorMessage(context.l10n, error)),
          ],
        ),
      ),
    );
  }
}
