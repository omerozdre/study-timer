import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/notifications/study_notifications.dart';
import '../../settings/viewmodels/settings_view_model.dart';
import '../../study/models/study_records.dart';
import '../../study/repositories/study_repository.dart';
import '../../study/viewmodels/study_view_model.dart';
import '../models/timer_error.dart';
import '../models/timer_run.dart';

class TimerViewModel extends ChangeNotifier {
  TimerViewModel(
    this._repository,
    this._study,
    this.settings,
    this._notifications,
  );

  final StudyRepository _repository;
  final StudyViewModel _study;
  final SettingsViewModel settings;
  final StudyNotifications _notifications;

  TimerRun? run;
  Timer? _ticker;
  DateTime now = DateTime.now();
  bool busy = false;
  TimerError? error;

  Future<void> restore() async {
    run = await _repository.loadTimer();
    await refresh();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(refresh());
    });
  }

  Future<void> refresh() async {
    if (busy) return;
    final previous = now;
    now = DateTime.now();
    final current = run;
    final deadline = current?.deadline;
    if (current != null && deadline != null && !now.isBefore(deadline)) {
      await _perform(() async {
        if (current.phase == TimerPhase.working) {
          await _finish(current, deadline, keepNotification: true);
        } else {
          await _replace(null, keepNotification: true);
        }
      }, clearError: false);
    } else if (current?.startedAt != null ||
        studyDay(previous) != studyDay(now)) {
      notifyListeners();
    }
  }

  Future<void> start(int lessonId, {int? workMinutes, int? breakMinutes}) =>
      _perform(() async {
        if (run != null) return;
        await _replace(
          TimerRun(
            lessonId: lessonId,
            target: workMinutes == null ? null : Duration(minutes: workMinutes),
            breakDuration: breakMinutes == null
                ? null
                : Duration(minutes: breakMinutes),
            phase: TimerPhase.working,
            startedAt: now,
          ),
        );
      });

  Future<void> pauseOrResume() => _perform(() async {
    final current = run;
    if (current == null) return;
    if (current.phase == TimerPhase.paused) {
      await _replace(current.transition(TimerPhase.working, start: now));
    } else if (current.phase == TimerPhase.working) {
      final deadline = current.deadline;
      if (deadline != null && !now.isBefore(deadline)) {
        await _finish(current, deadline);
      } else {
        await _replace(
          current.transition(TimerPhase.paused, work: current.workAt(now)),
        );
      }
    }
  });

  Future<void> finish() => _perform(() async {
    final current = run;
    if (current == null) return;
    if ({TimerPhase.working, TimerPhase.paused}.contains(current.phase)) {
      await _finish(current, now);
    }
  });

  Future<void> startBreak() => _perform(() async {
    final current = run;
    if (current == null ||
        current.phase != TimerPhase.readyForBreak ||
        current.breakDuration == null) {
      return;
    }
    await _replace(current.transition(TimerPhase.onBreak, start: now));
  });

  Future<void> skipBreak() => _perform(() async {
    if ({TimerPhase.readyForBreak, TimerPhase.onBreak}.contains(run?.phase)) {
      await _replace(null);
    }
  });

  Future<void> setNotifications(bool enabled) => _perform(() async {
    if (enabled && !await _notifications.requestPermission()) {
      error = TimerError.notificationPermissionDenied;
      return;
    }
    await settings.setNotifications(enabled);
    await _syncNotification();
  });

  Future<void> _finish(
    TimerRun current,
    DateTime time, {
    bool keepNotification = false,
  }) async {
    final work = current.workAt(time);
    final next = work.isEmpty || current.breakDuration == null
        ? null
        : current.transition(TimerPhase.readyForBreak, work: const []);
    await _repository.finishWork(current, time, next);
    run = next;
    await _study.reload();
    if (!keepNotification) await _syncNotification();
  }

  Future<void> _replace(TimerRun? next, {bool keepNotification = false}) async {
    await _repository.saveTimer(next);
    run = next;
    if (!keepNotification) await _syncNotification();
  }

  Future<void> _syncNotification() async {
    try {
      await _notifications.sync(
        settings.notificationsEnabled ? run?.deadline : null,
        isBreak: run?.phase == TimerPhase.onBreak,
      );
    } catch (_) {
      error = TimerError.notificationSchedulingFailed;
    }
  }

  Future<void> _perform(
    Future<void> Function() action, {
    bool clearError = true,
  }) async {
    if (busy) return;
    busy = true;
    now = DateTime.now();
    if (clearError) error = null;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      error = TimerError.operationFailed;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
