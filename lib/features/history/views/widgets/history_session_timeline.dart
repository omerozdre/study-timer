import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../../study/models/study_records.dart';

class HistorySessionTimeline extends StatelessWidget {
  const HistorySessionTimeline({super.key, required this.sessions});

  final List<List<StudyEntry>> sessions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
        child: Column(
          children: [
            for (var index = 0; index < sessions.length; index++)
              _SessionTimelineRow(
                parts: sessions[index],
                first: index == 0,
                last: index == sessions.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionTimelineRow extends StatelessWidget {
  const _SessionTimelineRow({
    required this.parts,
    required this.first,
    required this.last,
  });

  final List<StudyEntry> parts;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final duration = parts.fold(
      Duration.zero,
      (sum, entry) => sum + entry.span.duration,
    );
    final range = l10n.sessionTimeRange(
      timeLabel(parts.last.span.start, l10n.localeName),
      timeLabel(parts.first.span.end, l10n.localeName),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          parts.first.lessonName,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          range,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
    final durationPill = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          digitalDuration(duration),
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onPrimaryContainer,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );

    return Stack(
      children: [
        if (!first || !last)
          PositionedDirectional(
            start: 8,
            top: first ? 24 : 0,
            bottom: last ? null : 0,
            height: last ? 24 : null,
            width: 1,
            child: ColoredBox(color: colors.outlineVariant),
          ),
        PositionedDirectional(
          start: 3,
          top: 19,
          child: Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: first ? colors.primary : colors.surfaceContainerLow,
              border: Border.all(color: colors.primary, width: 2),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 13, 0, 13),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 265 ||
                  MediaQuery.textScalerOf(context).scale(14) > 21;
              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [details, const SizedBox(height: 6), durationPill],
                );
              }
              return Row(
                children: [
                  Expanded(child: details),
                  const SizedBox(width: 10),
                  durationPill,
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
