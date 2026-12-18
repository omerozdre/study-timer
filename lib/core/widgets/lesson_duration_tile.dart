import 'package:flutter/material.dart';

import '../formatters.dart';
import 'responsive_body.dart';

class LessonDurationTile extends StatelessWidget {
  const LessonDurationTile({
    super.key,
    required this.lesson,
    required this.duration,
  });

  final String lesson;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = useStackedTile(context, constraints.maxWidth);
          final time = Text(
            digitalDuration(duration),
            style: theme.textTheme.titleSmall,
          );
          return ListTile(
            leading: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: Icon(
                  Icons.menu_book_outlined,
                  color: colors.onPrimaryContainer,
                  size: 19,
                ),
              ),
            ),
            title: Text(lesson),
            subtitle: stacked ? time : null,
            trailing: stacked ? null : time,
          );
        },
      ),
    );
  }
}
