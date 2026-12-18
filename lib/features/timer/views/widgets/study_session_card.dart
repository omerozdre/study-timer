import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../../../core/widgets/digital_time.dart';
import '../../../../core/widgets/responsive_body.dart';
import '../../../../l10n/l10n.dart';
import '../../models/timer_run.dart';
import '../../viewmodels/timer_view_model.dart';
import '../timer_error_message.dart';

class StudySessionCard extends StatelessWidget {
  const StudySessionCard({
    super.key,
    required this.lessonName,
    required this.run,
    required this.timer,
  });

  final String lessonName;
  final TimerRun run;
  final TimerViewModel timer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final phase = run.phase;
    final status = switch (phase) {
      TimerPhase.working => run.isCountingUp ? l10n.freeStudy : l10n.studyLabel,
      TimerPhase.paused => l10n.paused,
      TimerPhase.readyForBreak => l10n.studySaved,
      TimerPhase.onBreak => l10n.breakLabel,
    };
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(lessonName, style: theme.textTheme.titleMedium),
        Text(
          status,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
    final clock = DigitalTime(
      digitalDuration(
        run.displayDurationAt(timer.now),
        roundUp: !run.isCountingUp,
      ),
      fontSize: 30,
      color: colors.primary,
    );
    final controls = switch (phase) {
      TimerPhase.working || TimerPhase.paused => [
        OutlinedButton.icon(
          onPressed: timer.busy ? null : timer.pauseOrResume,
          icon: Icon(
            phase == TimerPhase.paused
                ? Icons.play_arrow_rounded
                : Icons.pause_rounded,
          ),
          label: Text(
            phase == TimerPhase.paused ? l10n.resumeTimer : l10n.pauseTimer,
          ),
        ),
        TextButton(
          onPressed: timer.busy ? null : timer.finish,
          child: Text(l10n.finishAndSave),
        ),
      ],
      TimerPhase.readyForBreak => [
        OutlinedButton(
          onPressed: timer.busy ? null : timer.startBreak,
          child: Text(l10n.startBreak),
        ),
        TextButton(
          onPressed: timer.busy ? null : timer.skipBreak,
          child: Text(l10n.skipBreak),
        ),
      ],
      TimerPhase.onBreak => [
        OutlinedButton(
          onPressed: timer.busy ? null : timer.skipBreak,
          child: Text(l10n.endBreak),
        ),
      ],
    };
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                if (useStackedTile(context, constraints.maxWidth)) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [info, const SizedBox(height: 6), clock],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: info),
                    const SizedBox(width: 12),
                    Flexible(child: clock),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: controls),
            if (timer.error case final error?)
              Text(
                timerErrorMessage(l10n, error),
                style: TextStyle(color: colors.error),
              ),
          ],
        ),
      ),
    );
  }
}
