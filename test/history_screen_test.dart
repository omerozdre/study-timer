import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:study_timer/core/formatters.dart';
import 'package:study_timer/features/history/views/history_screen.dart';
import 'package:study_timer/features/study/models/study_records.dart';
import 'package:study_timer/features/study/repositories/study_repository.dart';
import 'package:study_timer/features/study/viewmodels/study_view_model.dart';
import 'package:study_timer/l10n/l10n.dart';

class _HistoryRepository implements StudyRepository {
  _HistoryRepository(this.records);

  final List<StudyEntry> records;

  @override
  Future<List<Lesson>> lessons() async => const [
    Lesson(1, 'Matematik'),
    Lesson(2, 'Fizik'),
  ];

  @override
  Future<List<StudyEntry>> entries() async => records;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('swiping and choosing a date updates only that day’s totals', (
    tester,
  ) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final lastWeek = DateTime(today.year, today.month, today.day - 7);
    final previousDay = DateTime(today.year, today.month, today.day - 8);

    StudyEntry entry(DateTime day, int id, String name, int minutes) =>
        StudyEntry(
          sessionId: id,
          lessonId: id,
          lessonName: name,
          day: studyDay(day),
          span: WorkSpan(day, day.add(Duration(minutes: minutes))),
        );

    final viewModel = StudyViewModel(
      _HistoryRepository([
        entry(today, 1, 'Matematik', 35),
        entry(previousDay, 2, 'Fizik', 15),
      ]),
    );
    addTearDown(viewModel.dispose);
    final semantics = tester.ensureSemantics();
    await viewModel.reload();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: viewModel,
        child: const MaterialApp(
          locale: studyAppLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: HistoryScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('00:35:00'), findsWidgets);
    expect(find.text('Matematik'), findsWidgets);
    expect(find.text('Fizik'), findsNothing);

    await tester.drag(find.byType(PageView), const Offset(650, 0));
    await tester.pumpAndSettle();
    expect(find.text('00:00:00'), findsOneWidget);
    expect(find.text(dayLabel(lastWeek, 'tr')), findsOneWidget);

    if (previousDay.weekday == DateTime.sunday) {
      await tester.tap(find.byTooltip('Önceki hafta'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.bySemanticsLabel(dayLabel(previousDay, 'tr')));
    await tester.pumpAndSettle();
    expect(find.text('00:15:00'), findsWidgets);
    expect(find.text('Fizik'), findsWidgets);
    expect(find.text('Matematik'), findsNothing);
    semantics.dispose();
  });
}
