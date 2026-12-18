class Lesson {
  const Lesson(
    this.id,
    this.name, {
    this.archived = false,
    this.removed = false,
  });

  final int id;
  final String name;
  final bool archived;
  final bool removed;
}

class WorkSpan {
  const WorkSpan(this.start, this.end);

  final DateTime start;
  final DateTime end;

  Duration get duration => end.difference(start);

  Iterable<WorkSpan> byDay() sync* {
    var cursor = start.toLocal();
    while (cursor.isBefore(end)) {
      final midnight = DateTime(cursor.year, cursor.month, cursor.day + 1);
      final boundary = midnight.isBefore(end) ? midnight : end;
      yield WorkSpan(cursor, boundary);
      cursor = boundary;
    }
  }
}

String studyDay(DateTime date) {
  final local = date.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

class StudyEntry {
  const StudyEntry({
    this.sessionId = 0,
    required this.lessonId,
    required this.lessonName,
    required this.day,
    required this.span,
  });

  final int sessionId;
  final int lessonId;
  final String lessonName;
  final String day;
  final WorkSpan span;
}

Map<String, Duration> totalsByLesson(Iterable<StudyEntry> entries) {
  final totals = <String, Duration>{};
  for (final entry in entries) {
    totals.update(
      entry.lessonName,
      (duration) => duration + entry.span.duration,
      ifAbsent: () => entry.span.duration,
    );
  }
  return totals;
}
