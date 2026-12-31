import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const _forest = Color(0xFF315C4C);
  static const _gold = Color(0xFFD8B77A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _forest,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: _Halo(size: 310, opacity: 0.045),
          ),
          Positioned(
            bottom: -155,
            left: -95,
            child: _Halo(size: 365, opacity: 0.055),
          ),
          SafeArea(
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, progress, child) => Opacity(
                  opacity: progress,
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - progress)),
                    child: child,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'A HOME FOR EVERY HOTEL STAY',
                        style: TextStyle(
                          color: Color(0xFFE2D9C6),
                          fontSize: 9,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 34),
                    const _HotelLogo(),
                    const SizedBox(height: 30),
                    const Text(
                      'STAYWISE',
                      style: TextStyle(
                        color: Color(0xFFFFFDF7),
                        fontSize: 29,
                        letterSpacing: 5.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'YOUR TRAVEL, THOUGHTFULLY ORGANIZED',
                      style: TextStyle(
                        color: Color(0xFFD4D9D0),
                        fontSize: 9,
                        letterSpacing: 1.45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: 38,
                      height: 2,
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Text(
                'MAKE YOURSELF AT HOME',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.48),
                  fontSize: 9,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HotelLogo extends StatelessWidget {
  const _HotelLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 142,
      height: 142,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.27),
          width: 1,
        ),
      ),
      child: Center(
        child: Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F3E9),
            borderRadius: BorderRadius.circular(38),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.apartment_rounded,
                size: 56,
                color: SplashScreen._forest,
              ),
              Positioned(
                top: 20,
                right: 23,
                child: Icon(
                  Icons.auto_awesome,
                  size: 15,
                  color: SplashScreen._gold.withValues(alpha: 0.95),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: opacity),
            width: 1,
          ),
        ),
      );
}
