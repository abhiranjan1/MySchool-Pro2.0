import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/router/app_router.dart';
import 'package:edu_connect/core/theme/app_theme.dart';
import 'package:edu_connect/core/widgets/global_loader.dart';
import 'package:edu_connect/presentation/providers/locale_provider.dart';
import 'package:edu_connect/presentation/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EduConnectApp extends ConsumerWidget {
  const EduConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('hi')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) =>
          GlobalLoaderOverlay(child: child ?? const SizedBox()),
    );
  }
}
