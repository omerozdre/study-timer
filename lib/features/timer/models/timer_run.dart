import '../../study/models/study_records.dart';

enum TimerPhase { working, paused, readyForBreak, onBreak }

class TimerRun {
  const TimerRun({
    required this.lessonId,
    required this.target,
    required this.breakDuration,
    required this.phase,
    this.spans = const [],
    this.startedAt,
  });

  final int lessonId;
  final Duration? target;
  final Duration? breakDuration;
  final TimerPhase phase;
  final List<WorkSpan> spans;
  final DateTime? startedAt;

  Duration get completed =>
      spans.fold(Duration.zero, (total, span) => total + span.duration);

  bool get isCountingUp =>
      target == null &&
      (phase == TimerPhase.working || phase == TimerPhase.paused);

  DateTime? get deadline {
    final limit = switch (phase) {
      TimerPhase.working => target,
      TimerPhase.onBreak => breakDuration,
      _ => null,
    };
    if (limit == null) return null;
    return startedAt!.add(
      phase == TimerPhase.working ? limit - completed : limit,
    );
  }

  List<WorkSpan> workAt(DateTime now) {
    if (phase != TimerPhase.working) return spans;
    final limit = deadline;
    final end = limit != null && now.isAfter(limit) ? limit : now;
    if (!end.isAfter(startedAt!)) return spans;
    return [...spans, WorkSpan(startedAt!, end)];
  }

  Duration displayDurationAt(DateTime now) {
    if (isCountingUp) {
      return workAt(
        now,
      ).fold(Duration.zero, (total, span) => total + span.duration);
    }
    final end = deadline;
    if (end == null) {
      return phase == TimerPhase.paused
          ? target! - completed
          : breakDuration ?? Duration.zero;
    }
    final remaining = end.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  TimerRun transition(
    TimerPhase next, {
    List<WorkSpan>? work,
    DateTime? start,
  }) => TimerRun(
    lessonId: lessonId,
    target: target,
    breakDuration: breakDuration,
    phase: next,
    spans: work ?? spans,
    startedAt: start,
  );

  Map<String, Object?> toJson() => {
    'lesson': lessonId,
    'target': target?.inMilliseconds,
    'break': breakDuration?.inMilliseconds,
    'phase': phase.name,
    'start': startedAt?.millisecondsSinceEpoch,
    'spans': [
      for (final span in spans)
        [span.start.millisecondsSinceEpoch, span.end.millisecondsSinceEpoch],
    ],
  };

  factory TimerRun.fromJson(Map<String, dynamic> json) {
    DateTime readTime(Object? value) =>
        DateTime.fromMillisecondsSinceEpoch(value as int);
    Duration? readDuration(Object? value) =>
        value == null ? null : Duration(milliseconds: value as int);

    return TimerRun(
      lessonId: json['lesson'] as int,
      target: readDuration(json['target']),
      breakDuration: readDuration(json['break']),
      phase: TimerPhase.values.byName(json['phase'] as String),
      startedAt: json['start'] == null ? null : readTime(json['start']),
      spans: [
        for (final span in json['spans'] as List<dynamic>)
          WorkSpan(readTime(span[0]), readTime(span[1])),
      ],
    );
  }
}
