import 'package:shared_preferences/shared_preferences.dart';

import '../../timer/models/study_duration.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  const SettingsRepository(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _workMinutesKey = 'workMinutes';
  static const _breakMinutesKey = 'breakMinutes';
  static const _notificationsKey = 'notifications';

  Future<AppSettings> load() async {
    final work = await _preferences.getInt(_workMinutesKey);
    final rest = await _preferences.getInt(_breakMinutesKey);
    final notifications = await _preferences.getBool(_notificationsKey);
    return AppSettings(
      workMinutes: work ?? StudyDuration.defaultWorkMinutes,
      breakMinutes: rest ?? StudyDuration.defaultBreakMinutes,
      notificationsEnabled: notifications ?? false,
    );
  }

  Future<void> saveDuration({required bool work, required int minutes}) =>
      _preferences.setInt(work ? _workMinutesKey : _breakMinutesKey, minutes);

  Future<void> saveNotifications(bool enabled) =>
      _preferences.setBool(_notificationsKey, enabled);
}
