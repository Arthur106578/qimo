import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'i18n.dart';
import 'pages/mode_select_page.dart';
import 'pages/study/study_pages.dart';
import 'pages/work/work_pages.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await AppStore.load();
  runApp(ScheduleBookApp(store: store));
}

class ScheduleBookApp extends StatefulWidget {
  const ScheduleBookApp({super.key, required this.store});
  final AppStore store;

  @override
  State<ScheduleBookApp> createState() => _ScheduleBookAppState();
}

class _ScheduleBookAppState extends State<ScheduleBookApp> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return MaterialApp(
          title: widget.store.t('appTitle'),
          debugShowCheckedModeBanner: false,
          theme: buildBookTheme(Brightness.light),
          darkTheme: buildBookTheme(Brightness.dark),
          themeMode: widget.store.themeMode,
          locale: widget.store.locale,
          supportedLocales: supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (locale, supported) {
            if (locale == null) return supported.first;
            return supported.firstWhere(
              (l) => l.languageCode == locale.languageCode,
              orElse: () => supported.first,
            );
          },
          home: RootPage(store: widget.store),
        );
      },
    );
  }
}

/// 根页面：先选模式（学习 / 工作），再进入对应模块外壳。
class RootPage extends StatefulWidget {
  const RootPage({super.key, required this.store});
  final AppStore store;

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  AppMode? _mode;

  @override
  Widget build(BuildContext context) {
    final mode = _mode;
    if (mode == null) {
      return ModeSelectPage(
        store: widget.store,
        onSelect: (m) => setState(() => _mode = m),
      );
    }
    return switch (mode) {
      AppMode.study => StudyShell(store: widget.store),
      AppMode.work => WorkShell(store: widget.store),
    };
  }
}
