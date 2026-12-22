import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/titan_theme.dart';

/// Luxury TITAN Club login experience.
///
/// UI/UX only. The existing authentication binding (field controllers,
/// validation and `context.go('/')` navigation) is preserved unchanged.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  static const String _subtitle = 'ELITE GYM & HIGH-PERFORMANCE CLUB';
  static const double _emblemStart = 0.00;
  static const double _titleStart = 0.12;
  static const double _cardStart = 0.24;
  static const double _formStart = 0.36;
  static const double _biometricStart = 0.48;
  static const double _socialStart = 0.58;

  final _titanIdController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _titanIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: TitanClubTheme.gold),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _signIn() {
    final id = _titanIdController.text.trim();
    final password = _passwordController.text;

    if (id.isEmpty || password.isEmpty) {
      _showError('ENTER TITAN ID AND PASSWORD');
      return;
    }
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Center column on large screens; edge-to-edge on phones.
    final columnWidth = size.width >= 620 ? 420.0 : size.width;

    return Scaffold(
      backgroundColor: TitanClubTheme.canvas,
      body: Stack(
        children: [
          const Positioned.fill(child: _BackgroundGlow()),
          SafeArea(
            child: Center(
              child: SizedBox(
                width: columnWidth,
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _AnimatedSection(
                        entrance: _entrance,
                        start: _emblemStart,
                        child: const _TitanEmblem(),
                      ),
                      _AnimatedSection(
                        entrance: _entrance,
                        start: _titleStart,
                        child: Column(
                          children: const [
                            SizedBox(height: 20),
                            _AppTitle(),
                            SizedBox(height: 8),
                            Text(
                              _subtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: TitanClubTheme.textFaint,
                                fontSize: 11,
                                letterSpacing: 3,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _AnimatedSection(
                        entrance: _entrance,
                        start: _cardStart,
                        child: const Padding(
                          padding: EdgeInsets.only(top: 34),
                          child: _WelcomeCard(),
                        ),
                      ),
                      _AnimatedSection(
                        entrance: _entrance,
                        start: _formStart,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: _LoginForm(
                            titanIdController: _titanIdController,
                            passwordController: _passwordController,
                            obscurePassword: _obscurePassword,
                            rememberMe: _rememberMe,
                            onSignIn: _signIn,
                            onTogglePassword: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            onRememberMeChanged: (value) => setState(
                              () => _rememberMe = value,
                            ),
                          ),
                        ),
                      ),
                      _AnimatedSection(
                        entrance: _entrance,
                        start: _biometricStart,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 22),
                          child: _BiometricButtons(onSignIn: _signIn),
                        ),
                      ),
                      _AnimatedSection(
                        entrance: _entrance,
                        start: _socialStart,
                        child: const Padding(
                          padding: EdgeInsets.only(top: 24),
                          child: _SocialDivider(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedSection extends StatelessWidget {
  const _AnimatedSection({
    required this.entrance,
    required this.start,
    required this.child,
  });

  final AnimationController entrance;
  final double start;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: entrance,
      curve: Interval(start, (start + 0.4).clamp(0.0, 1.0),
          curve: Curves.easeOut),
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: entrance,
        curve: Interval(start, (start + 0.4).clamp(0.0, 1.0),
            curve: Curves.easeOut),
      ),
    );
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(position: slide, child: child),
    );
  }
}

/// Subtle radial gold ambience anchored to the top of the canvas.
class _BackgroundGlow extends StatelessWidget {
  const _BackgroundGlow();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 0.62,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.65),
              radius: 0.85,
              colors: [
                const Color.fromRGBO(197, 160, 89, 0.16),
                const Color.fromRGBO(197, 160, 89, 0.05),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium gold "T" monogram built from vector primitives + typography.
/// No image assets required.
class _TitanEmblem extends StatelessWidget {
  const _TitanEmblem();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 116,
        height: 116,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [TitanClubTheme.gold, TitanClubTheme.goldDeep],
          ),
          boxShadow: [
            BoxShadow(
              color: TitanClubTheme.goldDeep.withValues(alpha: 0.35),
              blurRadius: 40,
              spreadRadius: 3,
            ),
          ],
        ),
        padding: const EdgeInsets.all(1.6),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: TitanClubTheme.canvas,
          ),
          child: CustomPaint(
            painter: _MonogramRingsPainter(),
            child: Center(
              child: Text(
                'T',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 46,
                      color: TitanClubTheme.gold,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                      height: 1,
                      shadows: const [
                        Shadow(
                          color: Color.fromRGBO(229, 193, 112, 0.45),
                          blurRadius: 18,
                        ),
                      ],
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two hairline gold rings + diagonal tick marks for a crafted-luxury emblem.
class _MonogramRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = math.min(size.width, size.height) / 2;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color.fromRGBO(229, 193, 112, 0.22);
    canvas.drawCircle(center, outer - 9, ringPaint);

    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [TitanClubTheme.gold, Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: outer));

    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2 + math.pi / 4;
      final r1 = outer - 17;
      final r2 = outer - 12;
      canvas.drawLine(
        center + Offset(math.cos(a) * r1, math.sin(a) * r1),
        center + Offset(math.cos(a) * r2, math.sin(a) * r2),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MonogramRingsPainter oldDelegate) => false;
}

class _AppTitle extends StatelessWidget {
  const _AppTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      'TITAN CLUB',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: TitanClubTheme.goldDeep,
            fontSize: 28,
            letterSpacing: 7,
            fontWeight: FontWeight.w600,
            shadows: const [
              Shadow(
                color: Color.fromRGBO(197, 160, 89, 0.3),
                blurRadius: 24,
              ),
            ],
          ),
    );
  }
}

/// Glassmorphism hero card framing the brand panel.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: TitanClubTheme.cardStroke, width: 1),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromRGBO(197, 160, 89, 0.08),
                    Color.fromRGBO(20, 23, 29, 0.4),
                  ],
                ),
                color: TitanClubTheme.card,
              ),
            ),
          ),
          const Positioned(
            top: 12,
            left: 14,
            child: _GoldCorner(alignment: Alignment.topLeft),
          ),
          const Positioned(
            top: 12,
            right: 14,
            child: _GoldCorner(alignment: Alignment.topRight),
          ),
          const Positioned(
            bottom: 12,
            left: 14,
            child: _GoldCorner(alignment: Alignment.bottomLeft),
          ),
          const Positioned(
            bottom: 12,
            right: 14,
            child: _GoldCorner(alignment: Alignment.bottomRight),
          ),
          Column(
            children: [
              Text(
                'Welcome Back, Titan',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Sign in to continue your journey',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Reusable gold hairline corner accent (mirrors existing dashboard style).
class _GoldCorner extends StatelessWidget {
  const _GoldCorner({required this.alignment});

  final Alignment alignment;

  BorderSide get _side =>
      const BorderSide(color: TitanClubTheme.goldDeep, width: 1.5);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: SizedBox(
        width: 12,
        height: 12,
        child: CustomPaint(
          painter: _CornerPainter(alignment: alignment, side: _side),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter({required this.alignment, required this.side});

  final Alignment alignment;
  final BorderSide side;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = side.color
      ..strokeWidth = side.width
      ..style = PaintingStyle.stroke;

    if (alignment.x.isNegative) {
      canvas.drawLine(
        Offset(0, size.height),
        Offset(0, size.height * 0.55),
        paint,
      );
    } else {
      canvas.drawLine(
        Offset(size.width, size.height),
        Offset(size.width, size.height * 0.55),
        paint,
      );
    }
    if (alignment.y.isNegative) {
      canvas.drawLine(
        Offset(size.width, 0),
        Offset(size.width * 0.45, 0),
        paint,
      );
    } else {
      canvas.drawLine(
        Offset(size.width, size.height),
        Offset(size.width * 0.45, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) =>
      oldDelegate.alignment != alignment || oldDelegate.side != side;
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.titanIdController,
    required this.passwordController,
    required this.obscurePassword,
    required this.rememberMe,
    required this.onSignIn,
    required this.onTogglePassword,
    required this.onRememberMeChanged,
  });

  final TextEditingController titanIdController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool rememberMe;
  final VoidCallback onSignIn;
  final VoidCallback onTogglePassword;
  final ValueChanged<bool> onRememberMeChanged;

  @override
  Widget build(BuildContext context) {
    return Form(
      child: FocusTraversalGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'MEMBER SIGN IN',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    letterSpacing: 2.4,
                    fontSize: 11,
                  ),
            ),
            const SizedBox(height: 12),
            _GlassTextField(
              controller: titanIdController,
              hint: 'Titan ID / Email',
              prefixIcon: Icons.badge_outlined,
              textInputAction: TextInputAction.next,
              textInputType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 14),
            _GlassTextField(
              controller: passwordController,
              hint: 'Password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onSignIn(),
              suffixIcon: IconButton(
                onPressed: onTogglePassword,
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: TitanClubTheme.textFaint,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _FormUtilitiesRow(
              rememberMe: rememberMe,
              onRememberMeChanged: onRememberMeChanged,
            ),
            const SizedBox(height: 20),
            _GradientSignInButton(onPressed: onSignIn),
          ],
        ),
      ),
    );
  }
}

class _FormUtilitiesRow extends StatelessWidget {
  const _FormUtilitiesRow({
    required this.rememberMe,
    required this.onRememberMeChanged,
  });

  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => onRememberMeChanged(!rememberMe),
            borderRadius: BorderRadius.circular(6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: Checkbox(
                    value: rememberMe,
                    onChanged: (value) => onRememberMeChanged(value ?? false),
                    activeColor: TitanClubTheme.gold,
                    checkColor: const Color(0xFF141005),
                    side: const BorderSide(color: TitanClubTheme.textFaint),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Remember me',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: TitanClubTheme.textSecondary,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const _ForgotPasswordButton(),
      ],
    );
  }
}

class _ForgotPasswordButton extends StatelessWidget {
  const _ForgotPasswordButton();

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        foregroundColor: TitanClubTheme.goldDeep,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        overlayColor: TitanClubTheme.goldDeep.withValues(alpha: 0.1),
      ),
      child: Text(
        'Forgot password?',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: TitanClubTheme.goldDeep,
            ),
      ),
    );
  }
}

/// Gold gradient, full-width primary CTA with a subtle press-scale effect.
class _GradientSignInButton extends StatefulWidget {
  const _GradientSignInButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_GradientSignInButton> createState() => _GradientSignInButtonState();
}

class _GradientSignInButtonState extends State<_GradientSignInButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    lowerBound: 0.97,
    upperBound: 1.0,
    value: 1.0,
  );

  bool _hovered = false;

  void _handleTap() {
    widget.onPressed();
    if (_pulse.value == _pulse.upperBound) {
      _pulse.reverse().then((_) {
        if (mounted) _pulse.forward();
      });
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: Semantics(
        button: true,
        label: 'Sign in',
        child: AnimatedScale(
          scale: _hovered ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: InkWell(
            onTap: _handleTap,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            child: ScaleTransition(
              scale: _pulse,
              child: Ink(
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    colors: [TitanClubTheme.gold, TitanClubTheme.goldDeep],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: TitanClubTheme.goldDeep
                          .withValues(alpha: _hovered ? 0.55 : 0.4),
                      blurRadius: _hovered ? 26 : 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'SIGN IN',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: const Color(0xFF141005),
                          fontSize: 13,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Divider that splits the form from the biometric section.
class _SocialDivider extends StatelessWidget {
  const _SocialDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: TitanClubTheme.cardStroke)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'OR',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(letterSpacing: 2, color: TitanClubTheme.textFaint),
          ),
        ),
        const Expanded(child: Divider(color: TitanClubTheme.cardStroke)),
      ],
    );
  }
}

/// Biometric login entry points. These are design placeholders only — the
/// project ships no biometric authentication service, so taps fall back to
/// the existing sign-in navigation.
class _BiometricButtons extends StatelessWidget {
  const _BiometricButtons({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _BiometricButton(
            icon: Icons.face_retouching_natural,
            label: 'Continue with Face ID',
            onPressed: onSignIn,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _BiometricButton(
            icon: Icons.fingerprint,
            label: 'Continue with Touch ID',
            onPressed: onSignIn,
          ),
        ),
      ],
    );
  }
}

class _BiometricButton extends StatelessWidget {
  const _BiometricButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: TitanClubTheme.goldDeep),
      label: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 10,
              letterSpacing: 0.6,
            ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: TitanClubTheme.textSecondary,
        side: const BorderSide(color: TitanClubTheme.cardStroke),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      ),
    );
  }
}

/// Dark glassmorphism input field: translucent fill, hairline stroke that
/// warms to champagne gold on focus.
class _GlassTextField extends StatelessWidget {
  const _GlassTextField({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.textInputAction,
    this.textInputType,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final TextInputType? textInputType;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      textInputAction: textInputAction,
      keyboardType: textInputType,
      onFieldSubmitted: onSubmitted,
      style: Theme.of(context).textTheme.bodyLarge,
      cursorColor: TitanClubTheme.gold,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        prefixIcon: Icon(prefixIcon, size: 20, color: TitanClubTheme.goldDeep),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: TitanClubTheme.gold, width: 1.3),
        ),
      ),
    );
  }
}