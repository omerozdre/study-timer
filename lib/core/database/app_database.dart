import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

Future<Database> openStudyDatabase() async {
  final databasePath = path.join(await getDatabasesPath(), 'study_timer.db');
  return openDatabase(
    databasePath,
    version: 2,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await ensureLessonRemovalColumn(db);
      }
    },
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE lessons (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          archived INTEGER NOT NULL DEFAULT 0,
          removed INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE TABLE work_entries (
          id INTEGER PRIMARY KEY,
          lesson_id INTEGER NOT NULL REFERENCES lessons(id),
          session_id INTEGER NOT NULL,
          day TEXT NOT NULL,
          started_ms INTEGER NOT NULL,
          ended_ms INTEGER NOT NULL
        )
      ''');
      await db.execute('CREATE INDEX work_entries_day ON work_entries(day)');
      await db.execute('''
        CREATE TABLE active_timer (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          state TEXT NOT NULL
        )
      ''');
    },
  );
}

Future<void> ensureLessonRemovalColumn(DatabaseExecutor db) async {
  final columns = await db.rawQuery('PRAGMA table_info(lessons)');
  if (columns.any((column) => column['name'] == 'removed')) return;

  await db.execute(
    'ALTER TABLE lessons ADD COLUMN removed INTEGER NOT NULL DEFAULT 0',
  );
}
