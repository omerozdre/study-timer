import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../timer/models/timer_run.dart';
import '../models/study_records.dart';

class StudyRepository {
  const StudyRepository(this._db);

  final Database _db;

  Future<List<Lesson>> lessons() async {
    final rows = await _db.query(
      'lessons',
      orderBy: 'archived, name COLLATE NOCASE',
    );
    return [
      for (final row in rows)
        Lesson(
          row['id'] as int,
          row['name'] as String,
          archived: row['archived'] == 1,
          removed: row['removed'] == 1,
        ),
    ];
  }

  Future<void> saveLesson(String name, {int? id}) async {
    if (id == null) {
      await _db.insert('lessons', {'name': name});
    } else {
      await _db.update(
        'lessons',
        {'name': name},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> removeLesson(int id) => _db.transaction((transaction) async {
    // A hot reload can leave the app using a connection opened before migration.
    await ensureLessonRemovalColumn(transaction);
    await transaction.update(
      'lessons',
      {'removed': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  });

  Future<List<StudyEntry>> entries() async {
    final rows = await _db.rawQuery('''
      SELECT w.*, l.name FROM work_entries w
      JOIN lessons l ON l.id = w.lesson_id
      ORDER BY w.day DESC, w.started_ms DESC
    ''');
    return [
      for (final row in rows)
        StudyEntry(
          sessionId: row['session_id'] as int,
          lessonId: row['lesson_id'] as int,
          lessonName: row['name'] as String,
          day: row['day'] as String,
          span: WorkSpan(
            DateTime.fromMillisecondsSinceEpoch(row['started_ms'] as int),
            DateTime.fromMillisecondsSinceEpoch(row['ended_ms'] as int),
          ),
        ),
    ];
  }

  Future<TimerRun?> loadTimer() async {
    final rows = await _db.query('active_timer', limit: 1);
    if (rows.isEmpty) return null;
    return TimerRun.fromJson(
      jsonDecode(rows.single['state'] as String) as Map<String, dynamic>,
    );
  }

  Future<void> saveTimer(TimerRun? timer) => _writeTimer(_db, timer);

  Future<void> finishWork(TimerRun timer, DateTime time, TimerRun? next) =>
      _db.transaction((transaction) async {
        if ((await transaction.query('active_timer', limit: 1)).isEmpty) return;
        final work = timer.workAt(time);
        for (final span in work.expand((span) => span.byDay())) {
          await transaction.insert('work_entries', {
            'lesson_id': timer.lessonId,
            'session_id': work.first.start.millisecondsSinceEpoch,
            'day': studyDay(span.start),
            'started_ms': span.start.millisecondsSinceEpoch,
            'ended_ms': span.end.millisecondsSinceEpoch,
          });
        }
        await _writeTimer(transaction, next);
      });

  Future<void> _writeTimer(DatabaseExecutor executor, TimerRun? timer) async {
    if (timer == null) {
      await executor.delete('active_timer');
    } else {
      await executor.insert('active_timer', {
        'id': 1,
        'state': jsonEncode(timer.toJson()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
}
