import 'package:flutter_test/flutter_test.dart';
import 'package:study_timer/features/study/models/study_records.dart';
import 'package:study_timer/features/timer/models/timer_run.dart';

void main() {
  test('free study restores without a deadline and excludes paused time', () {
    final start = DateTime(2026, 12, 17, 10);
    final run = TimerRun(
      lessonId: 1,
      target: null,
      breakDuration: null,
      phase: TimerPhase.working,
      startedAt: start,
    );
    final pausedAt = start.add(const Duration(minutes: 12));
    final paused = run.transition(
      TimerPhase.paused,
      work: run.workAt(pausedAt),
    );
    final restored = TimerRun.fromJson(paused.toJson());
    final resumedAt = pausedAt.add(const Duration(hours: 1));
    expect(restored.deadline, isNull);
    expect(restored.breakDuration, isNull);
    expect(restored.displayDurationAt(resumedAt), const Duration(minutes: 12));

    final resumed = restored.transition(TimerPhase.working, start: resumedAt);
    expect(resumed.deadline, isNull);
    expect(
      resumed.displayDurationAt(resumedAt.add(const Duration(minutes: 7))),
      const Duration(minutes: 19),
    );
  });

  test('pause and restore exclude paused time and cap late completion', () {
    final start = DateTime(2026, 12, 17, 10);
    final initial = TimerRun(
      lessonId: 1,
      target: const Duration(minutes: 25),
      breakDuration: const Duration(minutes: 5),
      phase: TimerPhase.working,
      startedAt: start,
    );
    final paused = initial.transition(
      TimerPhase.paused,
      work: initial.workAt(start.add(const Duration(minutes: 10))),
    );
    final resumed = TimerRun.fromJson(paused.toJson()).transition(
      TimerPhase.working,
      start: start.add(const Duration(hours: 1)),
    );
    expect(resumed.completed, const Duration(minutes: 10));
    expect(resumed.deadline, start.add(const Duration(minutes: 75)));
    final work = resumed.workAt(start.add(const Duration(hours: 2)));
    expect(work.map((span) => span.duration.inMinutes), [10, 15]);
  });

  test('an overnight interval contributes to both local dates', () {
    final span = WorkSpan(
      DateTime(2026, 12, 17, 23, 55),
      DateTime(2026, 12, 18, 0, 10),
    );
    final parts = span.byDay().toList();
    expect(parts.map((part) => studyDay(part.start)), [
      '2026-12-17',
      '2026-12-18',
    ]);
    expect(parts.map((part) => part.duration.inMinutes), [5, 10]);
  });
}
