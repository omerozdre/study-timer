import '../../../l10n/l10n.dart';
import '../models/timer_error.dart';

String timerErrorMessage(
  AppLocalizations l10n,
  TimerError error,
) => switch (error) {
  TimerError.notificationPermissionDenied => l10n.notificationPermissionDenied,
  TimerError.notificationSchedulingFailed => l10n.notificationSchedulingFailed,
  TimerError.operationFailed => l10n.timerOperationFailed,
};
