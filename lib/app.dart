import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';

import 'core/l10n.dart';
import 'data/providers.dart';
import 'features/home/home_page.dart';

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
      builder: (context, child) => GestureDetector(
        // 빈 곳을 누르면 키보드를 닫는다.
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: child,
      ),
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      supportedLocales: const [Locale('en'), Locale('ko')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: sanglimTheme(Brightness.light),
      darkTheme: sanglimTheme(Brightness.dark),
      home: const HomePage(),
    );
  }
}
