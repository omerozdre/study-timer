import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../core/widgets/minutes_dialog.dart';
import '../../timer/models/study_duration.dart';
import '../../timer/viewmodels/timer_view_model.dart';
import '../../timer/views/timer_error_message.dart';
import '../viewmodels/settings_view_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _changeDuration(
    BuildContext context, {
    required bool work,
  }) async {
    final settings = context.read<SettingsViewModel>();
    final result = await editMinutes(
      context,
      title: work
          ? context.l10n.defaultStudyTime
          : context.l10n.defaultBreakTime,
      initial: work ? settings.workMinutes : settings.breakMinutes,
      max: work ? StudyDuration.maxWorkMinutes : StudyDuration.maxBreakMinutes,
    );
    if (result != null) await settings.setDuration(work: work, minutes: result);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.timelapse),
                title: Text(context.l10n.defaultStudyTime),
                subtitle: Text(context.l10n.minutesShort(settings.workMinutes)),
                onTap: () => _changeDuration(context, work: true),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.coffee_outlined),
                title: Text(context.l10n.defaultBreakTime),
                subtitle: Text(
                  context.l10n.minutesShort(settings.breakMinutes),
                ),
                onTap: () => _changeDuration(context, work: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(context.l10n.timerNotifications),
            subtitle: Text(context.l10n.timerNotificationsDescription),
            value: settings.notificationsEnabled,
            onChanged: (value) async {
              final timer = context.read<TimerViewModel>();
              await timer.setNotifications(value);
              if (!context.mounted) return;
              if (timer.error case final error?) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(timerErrorMessage(context.l10n, error)),
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
