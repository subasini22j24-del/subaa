import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'screens/organizer_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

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
    return MaterialApp(
      title: 'Staywise',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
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
