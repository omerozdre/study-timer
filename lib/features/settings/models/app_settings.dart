import '../../timer/models/study_duration.dart';

class AppSettings {
  const AppSettings({
    this.workMinutes = StudyDuration.defaultWorkMinutes,
    this.breakMinutes = StudyDuration.defaultBreakMinutes,
    this.notificationsEnabled = false,
  });

  final int workMinutes;
  final int breakMinutes;
  final bool notificationsEnabled;

  AppSettings copyWith({
    int? workMinutes,
    int? breakMinutes,
    bool? notificationsEnabled,
  }) => AppSettings(
    workMinutes: workMinutes ?? this.workMinutes,
    breakMinutes: breakMinutes ?? this.breakMinutes,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
  );
}
