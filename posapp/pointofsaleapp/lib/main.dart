import 'package:flutter/material.dart';

import 'auth_api.dart';
import 'splash_screen.dart';
import 'theme.dart';

void main() => runApp(const PosApp());

class PosApp extends StatelessWidget {
  const PosApp({super.key, this.authGateway});

  final AuthGateway? authGateway;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppThemeController.isDarkMode,
      builder: (context, isDarkMode, _) => MaterialApp(
        title: 'POS Retail Pro',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          overscroll: false,
        ),
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);
          final textScale = mediaQuery.textScaler.scale(1);
          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: TextScaler.linear(
                textScale.clamp(1.0, 1.3).toDouble(),
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: SplashScreen(authGateway: authGateway),
      ),
    );
  }
}
