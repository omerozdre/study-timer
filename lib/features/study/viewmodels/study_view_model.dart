import 'package:flutter/foundation.dart';

import '../models/study_records.dart';
import '../repositories/study_repository.dart';

class StudyViewModel extends ChangeNotifier {
  StudyViewModel(this._repository);

  final StudyRepository _repository;
  Map<int, Lesson> _lessonsById = {};
  Map<String, List<StudyEntry>> _days = {};

  List<Lesson> get lessons => [
    for (final lesson in _lessonsById.values)
      if (!lesson.removed) lesson,
  ];

  String lessonName(int id) => _lessonsById[id]!.name;

  bool _isListed(int id) => _lessonsById[id]?.removed == false;

  Iterable<MapEntry<String, List<StudyEntry>>> get history => _days.entries;

  List<StudyEntry> entriesFor(String day) => _days[day] ?? const [];

  Iterable<List<StudyEntry>> sessionsFor(String day) {
    final sessions = <int, List<StudyEntry>>{};
    for (final entry in entriesFor(day)) {
      (sessions[entry.sessionId] ??= []).add(entry);
    }
    return sessions.values;
  }

  Map<String, Duration> totalsFor(
    DateTime date, {
    int? activeLessonId,
    List<WorkSpan> activeWork = const [],
    bool onlyListedLessons = false,
  }) {
    final day = studyDay(date);
    final entries = entriesFor(day);
    final totals = totalsByLesson(
      onlyListedLessons
          ? entries.where((entry) => _isListed(entry.lessonId))
          : entries,
    );
    if (activeLessonId == null ||
        activeWork.isEmpty ||
        (onlyListedLessons && !_isListed(activeLessonId))) {
      return totals;
    }
    final name = lessonName(activeLessonId);
    for (final span in activeWork.expand((span) => span.byDay())) {
      if (studyDay(span.start) != day) continue;
      totals.update(
        name,
        (duration) => duration + span.duration,
        ifAbsent: () => span.duration,
      );
    }
    return totals;
  }

  Future<void> reload() async {
    final updatedLessons = await _repository.lessons();
    final days = <String, List<StudyEntry>>{};
    for (final entry in await _repository.entries()) {
      (days[entry.day] ??= []).add(entry);
    }
    _lessonsById = {for (final lesson in updatedLessons) lesson.id: lesson};
    _days = days;
    notifyListeners();
  }

  Future<void> saveLesson(String name, {int? id}) async {
    await _repository.saveLesson(name, id: id);
    await reload();
  }

  Future<void> removeLesson(int id) async {
    await _repository.removeLesson(id);
    await reload();
  }
}
