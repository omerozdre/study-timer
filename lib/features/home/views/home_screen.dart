import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/widgets/digital_time.dart';
import '../../../core/widgets/empty_panel.dart';
import '../../../core/widgets/lesson_duration_tile.dart';
import '../../../l10n/l10n.dart';
import '../../lessons/views/lessons_screen.dart';
import '../../study/viewmodels/study_view_model.dart';
import '../../timer/viewmodels/timer_view_model.dart';
import '../../timer/views/session_setup_screen.dart';
import '../../timer/views/widgets/study_session_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenHistory});

  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<StudyViewModel>();
    final timer = context.watch<TimerViewModel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final viewport = MediaQuery.sizeOf(context);
    final compact = viewport.height < 480 || viewport.width < 350;
    final l10n = context.l10n;
    final active = timer.run;
    final activeWork = active?.workAt(timer.now) ?? const [];
    final totals = model.totalsFor(
      timer.now,
      activeLessonId: active?.lessonId,
      activeWork: activeWork,
    );
    final listedTotals = model.totalsFor(
      timer.now,
      activeLessonId: active?.lessonId,
      activeWork: activeWork,
      onlyListedLessons: true,
    );
    final total = totals.values.fold(
      Duration.zero,
      (sum, value) => sum + value,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.appName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    dayLabel(timer.now, l10n.localeName),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: l10n.historyTab,
              onPressed: onOpenHistory,
              icon: const Icon(Icons.bar_chart_rounded),
            ),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 0.66,
              colors: [
                colors.primary.withValues(alpha: 0.17),
                colors.surface.withValues(alpha: 0),
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: compact ? 20 : 38,
              horizontal: 12,
            ),
            child: Column(
              children: [
                Text(
                  l10n.todayStudyTime,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                DigitalTime(digitalDuration(total), color: colors.onSurface),
                if (active == null) ...[
                  const SizedBox(height: 13),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SessionSetupScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.startStudy),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (active != null)
          StudySessionCard(
            lessonName: model.lessonName(active.lessonId),
            run: active,
            timer: timer,
          ),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.todayLessons,
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LessonsScreen()),
              ),
              child: Text(l10n.myLessons),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (totals.isEmpty)
          EmptyPanel(Icons.book_outlined, l10n.emptyToday)
        else
          for (final entry in listedTotals.entries)
            LessonDurationTile(lesson: entry.key, duration: entry.value),
      ],
    );
  }
}
