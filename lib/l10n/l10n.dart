import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

const studyAppLocale = Locale('tr');

extension StudyLocalizations on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
