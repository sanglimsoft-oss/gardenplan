import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n.dart';
import 'data/providers.dart';
import 'features/home/home_page.dart';

const _accent = Color(0xFF3F6B4A);

ThemeData _theme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: _accent,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.neutral,
  );
  final dark = brightness == Brightness.dark;
  return ThemeData(
    colorScheme: scheme.copyWith(
      primary: dark ? const Color(0xFF9CCBA6) : _accent,
      onPrimary: dark ? const Color(0xFF10301A) : Colors.white,
    ),
    appBarTheme: const AppBarTheme(centerTitle: false),
  );
}

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    ref.listen(saveFailedProvider, (_, failed) {
      final messenger = _messenger.currentState;
      if (!failed || messenger == null) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            messenger.context.tr(
              'Could not save. Check the free space on this device.',
              '저장하지 못했습니다. 기기 저장 공간을 확인하세요.',
            ),
          ),
        ),
      );
    });
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      supportedLocales: const [Locale('en'), Locale('ko')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const HomePage(),
    );
  }
}
