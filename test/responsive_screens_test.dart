import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:study_timer/app.dart';
import 'package:study_timer/core/notifications/study_notifications.dart';
import 'package:study_timer/features/history/views/widgets/history_date_dialog.dart';
import 'package:study_timer/features/settings/repositories/settings_repository.dart';
import 'package:study_timer/features/settings/viewmodels/settings_view_model.dart';
import 'package:study_timer/features/study/models/study_records.dart';
import 'package:study_timer/features/study/repositories/study_repository.dart';
import 'package:study_timer/features/study/viewmodels/study_view_model.dart';
import 'package:study_timer/features/timer/models/timer_run.dart';
import 'package:study_timer/features/timer/viewmodels/timer_view_model.dart';

class _SettingsStub implements SettingsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StudyStub implements StudyRepository {
  static const lesson = Lesson(1, 'Matematik ve uzun ders adı');

  @override
  Future<List<Lesson>> lessons() async => const [lesson];

  @override
  Future<void> saveTimer(TimerRun? timer) async {}

  @override
  Future<List<StudyEntry>> entries() async {
    final today = DateUtils.dateOnly(DateTime.now());
    return [
      StudyEntry(
        sessionId: 1,
        lessonId: lesson.id,
        lessonName: lesson.name,
        day: studyDay(today),
        span: WorkSpan(today, today.add(const Duration(minutes: 40))),
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SilentNotifications implements StudyNotifications {
  @override
  Future<void> sync(DateTime? deadline, {required bool isBreak}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final (size, scale) in const [
    (Size(320, 568), 2.0),
    (Size(667, 320), 1.6),
    (Size(1024, 768), 1.0),
  ]) {
    testWidgets('main screens and calendar fit $size at text scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final repository = _StudyStub();
      final settings = SettingsViewModel(_SettingsStub());
      final study = StudyViewModel(repository);
      final timer = TimerViewModel(
        repository,
        study,
        settings,
        _SilentNotifications(),
      );
      addTearDown(timer.dispose);
      addTearDown(study.dispose);
      addTearDown(settings.dispose);
      await study.reload();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: study),
            ChangeNotifierProvider.value(value: timer),
          ],
          child: const StudyTimerApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final start = find.text('Çalışmaya başla');
      await tester.ensureVisible(start);
      await tester.pumpAndSettle();
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(find.text('Yeni oturum'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final setupButton = find.widgetWithText(FilledButton, 'Çalışmaya başla');
      await tester.ensureVisible(setupButton);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(setupButton).onPressed, isNull);
      final lesson = find.widgetWithText(ChoiceChip, _StudyStub.lesson.name);
      await tester.ensureVisible(lesson);
      await tester.pumpAndSettle();
      await tester.tap(lesson);
      await tester.pumpAndSettle();
      await tester.ensureVisible(setupButton);
      await tester.pumpAndSettle();
      await tester.tap(setupButton);
      await tester.pumpAndSettle();
      expect(timer.run?.phase, TimerPhase.working);
      expect(timer.run?.isCountingUp, isTrue);
      expect(timer.run?.breakDuration, isNull);
      expect(find.text('Bugünkü çalışma süren'), findsOneWidget);
      expect(find.text('Duraklat'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Geçmiş').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tarih seç'));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDatePicker), findsOneWidget);
      expect(tester.takeException(), isNull);
      final ok = find.descendant(
        of: find.byType(HistoryDateDialog),
        matching: find.byType(FilledButton),
      );
      await tester.ensureVisible(ok);
      await tester.pumpAndSettle();
      await tester.tap(ok);
      await tester.pumpAndSettle();
      expect(find.byType(HistoryDateDialog), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Ayarlar').last);
      await tester.pumpAndSettle();
      expect(find.text('Varsayılan çalışma'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
