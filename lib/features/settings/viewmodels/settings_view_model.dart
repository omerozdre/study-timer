import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._repository);

  final SettingsRepository _repository;
  AppSettings _settings = const AppSettings();

  int get workMinutes => _settings.workMinutes;
  int get breakMinutes => _settings.breakMinutes;
  bool get notificationsEnabled => _settings.notificationsEnabled;

  Future<void> load() async {
    _settings = await _repository.load();
  }

  Future<void> setDuration({required bool work, required int minutes}) async {
    await _repository.saveDuration(work: work, minutes: minutes);
    _settings = work
        ? _settings.copyWith(workMinutes: minutes)
        : _settings.copyWith(breakMinutes: minutes);
    notifyListeners();
  }

  Future<void> setNotifications(bool enabled) async {
    await _repository.saveNotifications(enabled);
    _settings = _settings.copyWith(notificationsEnabled: enabled);
    notifyListeners();
  }
}
