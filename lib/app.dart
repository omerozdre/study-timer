import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/responsive_body.dart';
import 'core/widgets/study_navigation_bar.dart';
import 'l10n/l10n.dart';
import 'features/history/views/history_screen.dart';
import 'features/home/views/home_screen.dart';
import 'features/settings/views/settings_screen.dart';
import 'features/study/models/study_records.dart';
import 'features/timer/viewmodels/timer_view_model.dart';

class StudyTimerApp extends StatelessWidget {
  const StudyTimerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => context.l10n.appName,
    debugShowCheckedModeBanner: false,
    locale: studyAppLocale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark,
    home: const _MainNavigation(),
  );
}

class _MainNavigation extends StatefulWidget {
  const _MainNavigation();

  @override
  State<_MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<_MainNavigation> {
  int _index = 0;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(context.read<TimerViewModel>().refresh()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: _index == 0
        ? null
        : AppBar(
            title: Text(
              _index == 1 ? context.l10n.historyTab : context.l10n.settingsTab,
            ),
          ),
    body: ResponsiveBody(
      bottomSafeArea: false,
      child: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onOpenHistory: () => setState(() => _index = 1)),
          HistoryScreen(
            key: ValueKey(
              context.select((TimerViewModel timer) => studyDay(timer.now)),
            ),
          ),
          const SettingsScreen(),
        ],
      ),
    ),
    bottomNavigationBar: StudyNavigationBar(
      index: _index,
      onSelect: (index) => setState(() => _index = index),
    ),
  );
}
