import 'package:material_ui/material_ui.dart';

const _forest = Color(0xFF315C4C);
const _ink = Color(0xFF24332F);
const _muted = Color(0xFF78817A);
const _paper = Color(0xFFF7F6F1);

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onContinueAsGuest,
  });

  final VoidCallback onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: _forest,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.apartment_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'STAYWISE',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 14,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _WelcomeIllustration(),
                  const SizedBox(height: 24),
                  Text(
                    'Your next stay,\nall in one place.',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: _ink,
                          height: 1.12,
                          letterSpacing: -0.8,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Keep reservations, dates, and the little details together. '
                    'More time to look forward to the trip.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () => _showAccountForm(context, isRegister: false),
                      style: FilledButton.styleFrom(
                        backgroundColor: _forest,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Log in',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 11),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () =>
                          _showAccountForm(context, isRegister: true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _forest,
                        side: const BorderSide(color: Color(0xFFC9D2C9)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Create an account',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton(
                      onPressed: onContinueAsGuest,
                      style: TextButton.styleFrom(foregroundColor: _muted),
                      child: const Text('Explore as a guest'),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Center(
                    child: Text(
                      'A THOUGHTFUL HOME FOR EVERY GETAWAY',
                      style: TextStyle(
                        color: Color(0xFF9A9F96),
                        fontSize: 9,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 166,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF426C59), Color(0xFF294A3D)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -37,
            top: -70,
            child: _Circle(size: 195, color: Colors.white.withValues(alpha: 0.06)),
          ),
          Positioned(
            left: -48,
            bottom: -96,
            child: _Circle(size: 176, color: const Color(0xFFD8B77A).withValues(alpha: 0.2)),
          ),
          Positioned(
            left: 21,
            top: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'YOUR TRAVEL JOURNAL',
                style: TextStyle(
                  color: Color(0xFFF4EBD8),
                  fontSize: 8,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Positioned(
            left: 21,
            bottom: 20,
            child: Row(
              children: [
                const Icon(Icons.hotel_rounded, color: Colors.white, size: 25),
                const SizedBox(width: 9),
                Text(
                  'A lovely place to land.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 34,
            bottom: 0,
            child: Container(
              width: 104,
              height: 110,
              padding: const EdgeInsets.fromLTRB(13, 16, 13, 0),
              decoration: BoxDecoration(
                color: const Color(0xFFE9E2D2).withValues(alpha: 0.9),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Column(
                children: [
                  for (var row = 0; row < 3; row++) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(
                        3,
                        (_) => Container(
                          width: 14,
                          height: 15,
                          decoration: BoxDecoration(
                            color: const Color(0xFF54715F),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            right: 15,
            bottom: 0,
            child: Container(
              width: 60,
              height: 75,
              decoration: BoxDecoration(
                color: const Color(0xFFDBB878).withValues(alpha: 0.9),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(9)),
              ),
              child: const Icon(
                Icons.window_outlined,
                color: Color(0xFF765F3D),
                size: 25,
              ),
            ),
          ),
          const Positioned(
            right: 156,
            top: 34,
            child: Icon(Icons.auto_awesome, color: Color(0xFFE2C990), size: 16),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}

void _showAccountForm(BuildContext context, {required bool isRegister}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _AccountForm(isRegister: isRegister),
  );
}

class _AccountForm extends StatefulWidget {
  const _AccountForm({required this.isRegister});

  final bool isRegister;

  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
        decoration: const BoxDecoration(
          color: _paper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5D9D1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  widget.isRegister ? 'Create your account' : 'Welcome back',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.isRegister
                      ? 'Save all your hotel details in one place.'
                      : 'Sign in to find your stays waiting for you.',
                  style: const TextStyle(color: _muted, fontSize: 14),
                ),
                const SizedBox(height: 20),
                if (widget.isRegister) ...[
                  TextFormField(
                    decoration: _inputDecoration('Your name', Icons.person_outline),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  keyboardType: TextInputType.emailAddress,
                  decoration:
                      _inputDecoration('Email address', Icons.mail_outline),
                  validator: (value) =>
                      value == null || !value.contains('@')
                          ? 'Enter a valid email address'
                          : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  obscureText: true,
                  decoration: _inputDecoration('Password', Icons.lock_outline),
                  validator: (value) => value == null || value.length < 8
                      ? 'Use at least 8 characters'
                      : null,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Account sign-in isn't connected yet. You can still explore "
                  'Staywise as a guest.',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Connect an authentication provider to continue.',
                            ),
                          ),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _forest,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(widget.isRegister ? 'Create account' : 'Log in'),
                  ),
                ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: _muted),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E5DF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E5DF)),
        ),
      );
}
