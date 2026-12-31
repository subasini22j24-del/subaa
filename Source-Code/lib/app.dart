import 'dart:async';

import 'package:flutter/material.dart';

import 'screens/organizer_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';

class StaywiseApp extends StatefulWidget {
  const StaywiseApp({super.key});

  @override
  State<StaywiseApp> createState() => _StaywiseAppState();
}

class _StaywiseAppState extends State<StaywiseApp> {
  bool _showSplash = true;
  bool _showWelcome = true;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(
      const Duration(milliseconds: 1700),
      () => setState(() => _showSplash = false),
    );
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF24332F);
    const forest = Color(0xFF315C4C);

    return MaterialApp(
      title: 'Staywise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F6F1),
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          brightness: Brightness.light,
          surface: const Color(0xFFF7F6F1),
        ),
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: ink,
              displayColor: ink,
            ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F6F1),
          foregroundColor: ink,
          surfaceTintColor: Colors.transparent,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: forest.withValues(alpha: 0.12),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        child: _showSplash
            ? const SplashScreen(key: ValueKey('splash'))
            : _showWelcome
                ? WelcomeScreen(
                    key: const ValueKey('welcome'),
                    onContinueAsGuest: () =>
                        setState(() => _showWelcome = false),
                  )
                : const OrganizerScreen(key: ValueKey('organizer')),
      ),
    );
  }
}
