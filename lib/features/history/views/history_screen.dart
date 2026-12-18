import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/digital_time.dart';
import '../../../core/widgets/empty_panel.dart';
import '../../../core/widgets/lesson_duration_tile.dart';
import '../../../l10n/l10n.dart';
import '../../study/models/study_records.dart';
import '../../study/viewmodels/study_view_model.dart';
import 'widgets/history_date_dialog.dart';
import 'widgets/history_session_timeline.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final _today = DateUtils.dateOnly(DateTime.now());
  late final _currentWeek = _weekStart(_today);
  late DateTime _selected = _today;
  final _weeks = PageController();
  int _weekIndex = 0;

  DateTime _offset(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  DateTime _weekStart(DateTime day) =>
      _offset(day, DateTime.monday - day.weekday);

  int _indexOf(DateTime day) {
    DateTime utc(DateTime date) =>
        DateTime.utc(date.year, date.month, date.day);
    return utc(_currentWeek).difference(utc(_weekStart(day))).inDays ~/ 7;
  }

  void _changeWeek(int index, DateTime firstDate) {
    if (_weekIndex == index) return;
    final weekday = _selected.weekday;
    final day = _offset(_currentWeek, -7 * index + weekday - DateTime.monday);
    setState(() {
      _weekIndex = index;
      _selected = day.isAfter(_today)
          ? _today
          : day.isBefore(firstDate)
          ? firstDate
          : day;
    });
  }

  Future<void> _pickDate(DateTime firstDate) async {
    final day = await showDialog<DateTime>(
      context: context,
      builder: (_) => HistoryDateDialog(
        initialDate: _selected,
        firstDate: firstDate,
        lastDate: _today,
      ),
    );
    if (!mounted || day == null) return;
    final index = _indexOf(day);
    setState(() {
      _selected = day;
      _weekIndex = index;
    });
    _weeks.jumpToPage(index);
  }

  void _goToWeek(int index) {
    _weeks.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _weeks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final model = context.watch<StudyViewModel>();
    final oldest = model.history.lastOrNull;
    final defaultStart = DateTime(_today.year - 1, _today.month, _today.day);
    final firstDate =
        oldest != null && DateTime.parse(oldest.key).isBefore(defaultStart)
        ? DateTime.parse(oldest.key)
        : defaultStart;
    final lastWeek = _indexOf(firstDate);
    final totals = model.totalsFor(_selected);
    final total = totals.values.fold(
      Duration.zero,
      (sum, duration) => sum + duration,
    );
    final sessions = model.sessionsFor(studyDay(_selected)).toList(growable: false);

    final dateTileHeight = 62 + MediaQuery.textScalerOf(context).scale(14);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
      children: [
        Card(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.previousWeek,
                      onPressed: _weekIndex < lastWeek
                          ? () => _goToWeek(_weekIndex + 1)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM(l10n.localeName).format(_selected),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.nextWeek,
                      onPressed: _weekIndex > 0
                          ? () => _goToWeek(_weekIndex - 1)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                    IconButton(
                      tooltip: l10n.selectHistoryDate,
                      onPressed: () => _pickDate(firstDate),
                      icon: const Icon(Icons.calendar_month_outlined),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: dateTileHeight,
                child: PageView.builder(
                  reverse: true,
                  controller: _weeks,
                  itemCount: lastWeek + 1,
                  onPageChanged: (index) => _changeWeek(index, firstDate),
                  itemBuilder: (context, index) {
                    final start = _offset(_currentWeek, -7 * index);
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 5,
                      ),
                      child: Row(
                        children: [
                          for (var offset = 0; offset < 7; offset++)
                            Expanded(
                              child: _DatePill(
                                date: _offset(start, offset),
                                today: DateUtils.isSameDay(
                                  _offset(start, offset),
                                  _today,
                                ),
                                hasStudy: model
                                    .entriesFor(
                                      studyDay(_offset(start, offset)),
                                    )
                                    .isNotEmpty,
                                selected: DateUtils.isSameDay(
                                  _offset(start, offset),
                                  _selected,
                                ),
                                onTap:
                                    _offset(start, offset).isAfter(_today) ||
                                        _offset(
                                          start,
                                          offset,
                                        ).isBefore(firstDate)
                                    ? null
                                    : () => setState(
                                        () =>
                                            _selected = _offset(start, offset),
                                      ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  dayLabel(_selected, l10n.localeName),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(l10n.totalWork),
                DigitalTime(
                  digitalDuration(total),
                  color: colors.primary,
                  fontSize: AppTypography.digitalSummarySize,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.byLesson, style: theme.textTheme.titleMedium),
        const SizedBox(height: 6),
        if (totals.isEmpty)
          EmptyPanel(Icons.history_rounded, l10n.emptyHistoryDay)
        else
          for (final entry in totals.entries)
            LessonDurationTile(lesson: entry.key, duration: entry.value),
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l10n.sessions, style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          HistorySessionTimeline(sessions: sessions),
        ],
      ],
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({
    required this.date,
    required this.selected,
    required this.today,
    required this.hasStudy,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool today;
  final bool hasStudy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = context.l10n.localeName;
    final foreground = selected
        ? colors.onPrimary
        : onTap == null
        ? colors.onSurfaceVariant.withValues(alpha: 0.55)
        : colors.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        selected: selected,
        button: true,
        enabled: onTap != null,
        label: dayLabel(date, locale),
        child: Material(
          color: selected ? colors.primary : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: today && !selected
                ? BorderSide(color: colors.primary)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          DateFormat.E(locale).format(date),
                          maxLines: 1,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.d(locale).format(date),
                        maxLines: 1,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox.square(
                    dimension: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: hasStudy
                            ? (selected ? foreground : colors.primary)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
