import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/service_providers.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const BooksApp(),
    ),
  );
}

/// Root widget configuring ThemeData, RTL/LTR Directionality, and GoRouter.
class BooksApp extends ConsumerWidget {
  const BooksApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);
    final strings = AppStrings(settings.isArabic);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: strings.appTitle,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.buildLightTheme(isArabic: settings.isArabic),
      darkTheme: AppTheme.buildDarkTheme(isArabic: settings.isArabic),
      routerConfig: router,
      builder: (context, child) {
        return Directionality(
          textDirection:
              settings.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
