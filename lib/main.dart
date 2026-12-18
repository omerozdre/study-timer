import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'core/notifications/study_notifications.dart';
import 'features/settings/repositories/settings_repository.dart';
import 'features/settings/viewmodels/settings_view_model.dart';
import 'features/study/repositories/study_repository.dart';
import 'features/study/viewmodels/study_view_model.dart';
import 'features/timer/viewmodels/timer_view_model.dart';
import 'l10n/l10n.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _Startup());
}

class _Startup extends StatefulWidget {
  const _Startup();

  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  late Future<Widget> _app = _load();

  Future<Widget> _load() async {
    final database = await openStudyDatabase();
    final repository = StudyRepository(database);
    final study = StudyViewModel(repository);
    final settings = SettingsViewModel(
      SettingsRepository(SharedPreferencesAsync()),
    );
    final notifications = StudyNotifications(
      lookupAppLocalizations(studyAppLocale),
    );
    final timer = TimerViewModel(repository, study, settings, notifications);
    try {
      await settings.load();
      await study.reload();
      try {
        await notifications.initialize();
      } catch (error) {
        debugPrint('Local notification initialization failed: $error');
      }
      await timer.restore();
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => settings, lazy: false),
          ChangeNotifierProvider(create: (_) => study, lazy: false),
          ChangeNotifierProvider(create: (_) => timer, lazy: false),
        ],
        child: const StudyTimerApp(),
      );
    } catch (_) {
      timer.dispose();
      settings.dispose();
      study.dispose();
      await database.close();
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Widget>(
    future: _app,
    builder: (context, snapshot) {
      if (snapshot.hasData) return snapshot.requireData;
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: studyAppLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: snapshot.hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(context.l10n.startupError),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => setState(() => _app = _load()),
                          child: Text(context.l10n.retry),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        ),
      );
    },
  );
}
