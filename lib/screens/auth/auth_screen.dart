import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../widgets/syncora_logo.dart';

const Color _green = Color(0xFF00D68F);
const Color _background = Color(0xFF070B10);
const Color _muted = Color(0xFF91A0AF);

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _motion;
  late final AnimationController _intro;

  bool isLogin = true;
  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // Continuous motion for the entire scene.
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();

    // Entrance animation.
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _intro.forward();
  }

  @override
  void dispose() {
    _motion.dispose();
    _intro.dispose();

    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  Widget reveal(Widget child, double start, double end) {
    final animation = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.16),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  Future<void> handleAuth() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      if (isLogin) {
        await _authService.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        if (!mounted) return;

        Navigator.of(
          context,
          rootNavigator: true,
        ).popUntil((route) => route.isFirst);
      } else {
        final response = await _authService.signUp(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
        );

        if (!mounted) return;

        if (response.session == null) {
          showMessage(
            'Registration successful. Confirm your email before signing in.',
            success: true,
          );

          setState(() {
            isLogin = true;
            isLoading = false;
          });

          _formKey.currentState?.reset();
          return;
        }

        Navigator.of(
          context,
          rootNavigator: true,
        ).popUntil((route) => route.isFirst);
      }
    } on Exception catch (error) {
      if (!mounted) return;
      showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: success
              ? const Color(0xFF137B58)
              : const Color(0xFF9E343B),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void toggleMode() {
    if (isLoading) return;

    FocusScope.of(context).unfocus();

    setState(() => isLogin = !isLogin);
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _motion,
              builder: (context, _) {
                return CustomPaint(
                  painter: _LivingBackgroundPainter(_motion.value),
                );
              },
            ),
          ),

          Positioned(
            top: 100,
            right: 80,
            child: Drift(
              controller: _motion,
              phase: 1.2,
              distance: 24,
              rotation: 0.12,
              child: const _Orb(size: 120),
            ),
          ),

          Positioned(
            bottom: 80,
            left: 35,
            child: Drift(
              controller: _motion,
              phase: 3.5,
              distance: 30,
              rotation: -0.10,
              child: const _Orb(size: 85),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 980;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          reveal(_buildTopBar(wide), 0.0, 0.3),

                          Expanded(
                            child: wide
                                ? _buildDesktop(constraints)
                                : _buildMobile(),
                          ),

                          reveal(_buildFooter(), 0.6, 1.0),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool wide) {
    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 50 : 20, 18, wide ? 50 : 20, 12),
      child: Row(
        children: [
          Drift(
            controller: _motion,
            phase: 0,
            distance: 7,
            rotation: 0.09,
            child: SyncoraLogo(
              iconSize: wide ? 39 : 34,
              showText: false,
              animate: true,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'SYNCORA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.8,
            ),
          ),
          const SizedBox(width: 12),
          if (wide)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.08),
                border: Border.all(color: _green.withValues(alpha: 0.25)),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                'INTELLIGENCE PLATFORM',
                style: TextStyle(
                  color: _green,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          const Spacer(),
          TextButton.icon(
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.arrow_back_rounded, size: 16),
            label: const Text('Back to website'),
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktop(BoxConstraints constraints) {
    final bool compact = constraints.maxHeight < 820;

    return Padding(
      padding: EdgeInsets.fromLTRB(42, compact ? 8 : 20, 42, compact ? 8 : 25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 11, child: _buildShowcase(compact: compact)),
          SizedBox(width: compact ? 28 : 42),
          Expanded(
            flex: 9,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 490),
                child: reveal(
                  Drift(
                    controller: _motion,
                    phase: 1.6,
                    distance: 13,
                    rotation: 0.018,
                    child: _buildAuthPanel(),
                  ),
                  0.18,
                  0.95,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobile() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 490),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              reveal(_buildMobileHeading(), 0.05, 0.45),
              const SizedBox(height: 25),
              reveal(
                Drift(
                  controller: _motion,
                  phase: 1.5,
                  distance: 9,
                  rotation: 0.012,
                  child: _buildAuthPanel(),
                ),
                0.18,
                0.95,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileHeading() {
    return Column(
      children: [
        const Text(
          'YOUR OPERATIONS. IN PERFECT SYNC.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _green,
            fontSize: 9,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Clarity for\nevery '),
              TextSpan(
                text: 'move.',
                style: TextStyle(color: _green),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 38,
            height: 1.1,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'One connected workspace to track inventory, coordinate orders, and keep your business moving.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _muted, fontSize: 12, height: 1.7),
        ),
      ],
    );
  }

  Widget _buildShowcase({bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        reveal(
          const Row(
            children: [
              _PulseDot(),
              SizedBox(width: 10),
              Text(
                'YOUR OPERATIONS. IN PERFECT SYNC.',
                style: TextStyle(
                  color: _green,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          0.02,
          0.32,
        ),

        SizedBox(height: compact ? 14 : 25),

        Drift(
          controller: _motion,
          phase: 0.4,
          distance: 7,
          rotation: 0.008,
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Clarity for\nevery '),
                TextSpan(
                  text: 'move.',
                  style: const TextStyle(color: _green),
                ),
              ],
            ),
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 48 : 57,
              height: 1.06,
              fontWeight: FontWeight.w900,
              letterSpacing: -2.5,
            ),
          ),
        ),

        SizedBox(height: compact ? 12 : 20),

        SizedBox(
          width: 440,
          child: Text(
            'One connected workspace to track inventory, coordinate orders, and keep your business moving with confidence.',
            style: TextStyle(
              color: _muted,
              fontSize: compact ? 13 : 14,
              height: 1.7,
            ),
          ),
        ),

        SizedBox(height: compact ? 18 : 35),

        Drift(
          controller: _motion,
          phase: 2.4,
          distance: 15,
          rotation: 0.025,
          child: _buildOperationsCard(compact: compact),
        ),

        SizedBox(height: compact ? 16 : 28),

        Wrap(
          spacing: 22,
          runSpacing: 10,
          children: const [
            _TrustItem(icon: Icons.shield_outlined, label: 'Secure access'),
            _TrustItem(icon: Icons.insights_rounded, label: 'Live insights'),
            _TrustItem(icon: Icons.hub_outlined, label: 'Connected workflow'),
          ],
        ),
      ],
    );
  }

  Widget _buildOperationsCard({bool compact = false}) {
    return HoverCard(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 570),
        padding: EdgeInsets.all(compact ? 16 : 21),
        decoration: BoxDecoration(
          color: const Color(0xE8111923),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: _green.withValues(alpha: 0.17)),
          boxShadow: [
            BoxShadow(
              color: _green.withValues(alpha: 0.08),
              blurRadius: 35,
              spreadRadius: 1,
            ),
            const BoxShadow(
              color: Colors.black54,
              blurRadius: 35,
              offset: Offset(0, 20),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'OPERATIONS OVERVIEW',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 9,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                _OnlinePill(controller: _motion),
              ],
            ),

            SizedBox(height: compact ? 12 : 20),

            Row(
              children: [
                Expanded(
                  child: Drift(
                    controller: _motion,
                    phase: 0,
                    distance: 10,
                    rotation: 0.04,
                    child: const _MetricTile(
                      label: 'PRODUCTS',
                      value: '1,240',
                      delta: '+8.4%',
                      icon: Icons.inventory_2_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Drift(
                    controller: _motion,
                    phase: 2.1,
                    distance: 13,
                    rotation: -0.04,
                    child: const _MetricTile(
                      label: 'ORDERS',
                      value: '856',
                      delta: '+12.6%',
                      icon: Icons.shopping_bag_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Drift(
                    controller: _motion,
                    phase: 4.2,
                    distance: 11,
                    rotation: 0.035,
                    child: const _MetricTile(
                      label: 'EFFICIENCY',
                      value: '98.2%',
                      delta: '+4.1%',
                      icon: Icons.bolt_rounded,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: compact ? 14 : 22),

            const Row(
              children: [
                Text(
                  'ACTIVITY FLOW',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 9,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Spacer(),
                Text(
                  'LIVE MOVEMENT',
                  style: TextStyle(
                    color: _green,
                    fontSize: 8,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),

            SizedBox(height: compact ? 7 : 10),

            SizedBox(
              height: compact ? 70 : 95,
              child: _ActivityChart(controller: _motion),
            ),

            SizedBox(height: compact ? 9 : 14),

            Container(height: 1, color: Colors.white12),

            SizedBox(height: compact ? 9 : 13),

            const Row(
              children: [
                Icon(Icons.bolt_rounded, color: _green, size: 15),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Inventory and order activity in one place',
                    style: TextStyle(color: Colors.white60, fontSize: 10),
                  ),
                ),
                Icon(Icons.north_east_rounded, color: Colors.white38, size: 14),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthPanel() {
    return HoverCard(
      enabled: false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 480 ? 23 : 34,
        ),
        decoration: BoxDecoration(
          color: const Color(0xF2111923),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _green.withValues(alpha: 0.24)),
          boxShadow: [
            BoxShadow(
              color: _green.withValues(alpha: 0.09),
              blurRadius: 50,
              spreadRadius: 2,
            ),
            const BoxShadow(
              color: Colors.black54,
              blurRadius: 45,
              offset: Offset(0, 24),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _green.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _green.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      isLogin ? 'MEMBER ACCESS' : 'NEW WORKSPACE',
                      style: const TextStyle(
                        color: _green,
                        fontSize: 8,
                        letterSpacing: 1.35,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: Colors.white38,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'SECURE SESSION',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 8,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 27),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.08, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  key: ValueKey(isLogin),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isLogin ? 'Welcome back.' : 'Get started.',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.2,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      isLogin
                          ? 'Sign in to pick up where your operations left off.'
                          : 'Create your account and bring your operations together.',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 27),

              AnimatedSize(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOutCubic,
                child: Column(
                  children: [
                    if (!isLogin) ...[
                      _buildInput(
                        label: 'Full name',
                        hint: 'Enter your full name',
                        controller: _nameController,
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 14),
                    ],

                    _buildInput(
                      label: 'Email address',
                      hint: 'you@company.com',
                      controller: _emailController,
                      icon: Icons.alternate_email_rounded,
                      keyboard: TextInputType.emailAddress,
                    ),

                    if (!isLogin) ...[
                      const SizedBox(height: 14),
                      _buildInput(
                        label: 'Phone number',
                        hint: 'Enter your phone number',
                        controller: _phoneController,
                        icon: Icons.call_outlined,
                        keyboard: TextInputType.phone,
                      ),
                    ],

                    const SizedBox(height: 14),

                    _buildInput(
                      label: 'Password',
                      hint: 'Enter your password',
                      controller: _passwordController,
                      icon: Icons.key_rounded,
                      password: true,
                    ),
                  ],
                ),
              ),

              if (isLogin) ...[
                const SizedBox(height: 9),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Use your registered account credentials',
                    style: TextStyle(color: Colors.white38, fontSize: 10),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              _AnimatedSubmitButton(
                controller: _motion,
                loading: isLoading,
                login: isLogin,
                onPressed: handleAuth,
              ),

              const SizedBox(height: 23),

              Row(
                children: [
                  Expanded(
                    child: Divider(color: Colors.white.withValues(alpha: 0.10)),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 13),
                    child: Text(
                      'SECURE WORKSPACE ACCESS',
                      style: TextStyle(
                        color: Colors.white30,
                        fontSize: 8,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: Colors.white.withValues(alpha: 0.10)),
                  ),
                ],
              ),

              const SizedBox(height: 21),

              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      isLogin ? 'New to SYNCORA? ' : 'Already have access? ',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    GestureDetector(
                      onTap: toggleMode,
                      child: Text(
                        isLogin ? 'Create an account' : 'Sign in instead',
                        style: const TextStyle(
                          color: _green,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    bool password = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 9,
              letterSpacing: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          obscureText: password && obscurePassword,
          keyboardType: keyboard,
          textInputAction: password
              ? TextInputAction.done
              : TextInputAction.next,
          onFieldSubmitted: password ? (_) => handleAuth() : null,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          cursorColor: _green,
          validator: (value) {
            final text = value?.trim() ?? '';

            if (text.isEmpty) {
              return '$label is required';
            }

            if (label == 'Email address' &&
                !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
              return 'Enter a valid email address';
            }

            if (label == 'Password' && (value?.length ?? 0) < 6) {
              return 'Password must contain at least 6 characters';
            }

            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 14, right: 11),
              child: Icon(
                icon,
                color: _green.withValues(alpha: 0.85),
                size: 18,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 44),
            suffixIcon: password
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.white38,
                      size: 18,
                    ),
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFF0A1119),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 18,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.09),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: _green, width: 1.3),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: Color(0xFFE16B75)),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(color: Color(0xFFE16B75)),
            ),
            errorStyle: const TextStyle(color: Color(0xFFFF8790), fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.copyright_rounded, color: Colors.white24, size: 11),
          SizedBox(width: 5),
          Text(
            '2026 SYNCORA',
            style: TextStyle(
              color: Colors.white30,
              fontSize: 9,
              letterSpacing: 1,
            ),
          ),
          SizedBox(width: 13),
          Icon(Icons.circle, color: _green, size: 4),
          SizedBox(width: 13),
          Text(
            'INVENTORY INTELLIGENCE SYSTEM',
            style: TextStyle(
              color: Colors.white30,
              fontSize: 9,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// CONTINUOUS FLOATING MOTION
// ------------------------------------------------------------

class Drift extends StatelessWidget {
  const Drift({
    super.key,
    required this.controller,
    required this.child,
    this.phase = 0,
    this.distance = 12,
    this.rotation = 0.025,
    this.speed = 1,
  });

  final Animation<double> controller;
  final Widget child;
  final double phase;
  final double distance;
  final double rotation;
  final double speed;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final angle = controller.value * math.pi * 2 * speed + phase;

        final vertical = math.sin(angle);
        final horizontal = math.cos(angle * 0.72);

        return Transform.translate(
          offset: Offset(horizontal * distance * 0.65, vertical * distance),
          child: Transform.rotate(
            angle: vertical * rotation,
            child: Transform.scale(
              scale: 1 + vertical.abs() * 0.008,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------
// HOVER INTERACTION
// ------------------------------------------------------------

class HoverCard extends StatefulWidget {
  const HoverCard({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        if (widget.enabled) setState(() => hovered = true);
      },
      onExit: (_) {
        if (widget.enabled) setState(() => hovered = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..translate(0.0, hovered ? -9.0 : 0.0)
          ..rotateZ(hovered ? -0.004 : 0.0),
        child: widget.child,
      ),
    );
  }
}

// ------------------------------------------------------------
// ANIMATED SUBMIT BUTTON
// ------------------------------------------------------------

class _AnimatedSubmitButton extends StatefulWidget {
  const _AnimatedSubmitButton({
    required this.controller,
    required this.loading,
    required this.login,
    required this.onPressed,
  });

  final Animation<double> controller;
  final bool loading;
  final bool login;
  final VoidCallback onPressed;

  @override
  State<_AnimatedSubmitButton> createState() => _AnimatedSubmitButtonState();
}

class _AnimatedSubmitButtonState extends State<_AnimatedSubmitButton> {
  bool hovered = false;
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() {
        hovered = false;
        pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) {
          if (!widget.loading) setState(() => pressed = true);
        },
        onTapCancel: () => setState(() => pressed = false),
        onTapUp: (_) => setState(() => pressed = false),
        child: AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            final t = widget.controller.value * math.pi * 2;

            final pulse = 0.5 + 0.5 * math.sin(t * 2);

            return AnimatedScale(
              scale: pressed ? 0.96 : (hovered ? 1.025 : 1),
              duration: const Duration(milliseconds: 170),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 57,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: _green.withValues(
                        alpha: 0.18 + pulse * 0.20 + (hovered ? 0.15 : 0),
                      ),
                      blurRadius: hovered ? 35 : 20 + pulse * 15,
                      spreadRadius: hovered ? 3 : 1,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Material(
                          color: _green,
                          child: InkWell(
                            onTap: widget.loading ? null : widget.onPressed,
                            child: Center(
                              child: widget.loading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF03130D),
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          widget.login
                                              ? 'SIGN IN TO SYNCORA'
                                              : 'CREATE MY ACCOUNT',
                                          style: const TextStyle(
                                            color: Color(0xFF03130D),
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.1,
                                            fontSize: 11,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Color(0xFF03130D),
                                          size: 18,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),

                      // A visible moving light beam.
                      if (!widget.loading)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: FractionallySizedBox(
                              widthFactor: 0.24,
                              alignment: Alignment(
                                -1.5 + (widget.controller.value * 5),
                                0,
                              ),
                              child: Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.rotationZ(-0.25),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Colors.white.withValues(alpha: 0.38),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// METRIC CARDS
// ------------------------------------------------------------

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.delta,
    required this.icon,
  });

  final String label;
  final String value;
  final String delta;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return HoverCard(
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xFF17232C),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: _green.withValues(alpha: 0.13)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _green, size: 14),
                const Spacer(),
                Text(
                  delta,
                  style: const TextStyle(
                    color: _green,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 7,
                letterSpacing: 0.7,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// SMALL COMPONENTS
// ------------------------------------------------------------

class _Orb extends StatelessWidget {
  const _Orb({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              _green.withValues(alpha: 0.17),
              _green.withValues(alpha: 0.035),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseDot extends StatelessWidget {
  const _PulseDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: _green,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.8),
            blurRadius: 13,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}

class _OnlinePill extends StatelessWidget {
  const _OnlinePill({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final pulse = 0.5 + 0.5 * math.sin(controller.value * math.pi * 4);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: _green.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _green.withValues(alpha: 0.18)),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.5 + pulse * 0.5),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _green.withValues(alpha: pulse * 0.8),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'SYSTEM ONLINE',
                style: TextStyle(
                  color: _green,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _green, size: 15),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 10),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------
// ANIMATED ACTIVITY CHART
// ------------------------------------------------------------

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _ActivityPainter(controller.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _ActivityPainter extends CustomPainter {
  _ActivityPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 0.7;

    for (int i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    const values = [0.76, 0.66, 0.72, 0.43, 0.54, 0.31, 0.40, 0.18, 0.28, 0.10];

    final points = List<Offset>.generate(
      values.length,
      (i) =>
          Offset(size.width * i / (values.length - 1), size.height * values[i]),
    );

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length - 1; i++) {
      final mid = Offset(
        (points[i].dx + points[i + 1].dx) / 2,
        (points[i].dy + points[i + 1].dy) / 2,
      );

      path.quadraticBezierTo(points[i].dx, points[i].dy, mid.dx, mid.dy);
    }

    path.lineTo(points.last.dx, points.last.dy);

    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      area,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x5500D68F), Color(0x0000D68F)],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = _green.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = _green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // The highlighted point continuously travels in both directions.
    final movement = (0.5 - 0.5 * math.cos(progress * math.pi * 2));

    final metric = path.computeMetrics().first;
    final tangent = metric.getTangentForOffset(metric.length * movement);

    if (tangent != null) {
      final point = tangent.position;

      canvas.drawCircle(
        point,
        12,
        Paint()
          ..color = _green.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      canvas.drawCircle(point, 4, Paint()..color = Colors.white);

      canvas.drawCircle(point, 2.5, Paint()..color = _green);
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// ------------------------------------------------------------
// FULL-SCREEN MOVING BACKGROUND
// ------------------------------------------------------------

class _LivingBackgroundPainter extends CustomPainter {
  _LivingBackgroundPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final t = progress * math.pi * 2;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF080F15), Color(0xFF070B10), Color(0xFF091714)],
        ).createShader(rect),
    );

    // Large moving ambient lights.
    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 85);

    glow.color = _green.withValues(alpha: 0.10);

    canvas.drawCircle(
      Offset(
        size.width * (0.19 + 0.07 * math.sin(t)),
        size.height * (0.30 + 0.06 * math.cos(t)),
      ),
      size.width * 0.20,
      glow,
    );

    glow.color = const Color(0xFF087A69).withValues(alpha: 0.10);

    canvas.drawCircle(
      Offset(
        size.width * (0.82 + 0.05 * math.cos(t * 0.7)),
        size.height * (0.72 + 0.04 * math.sin(t)),
      ),
      size.width * 0.23,
      glow,
    );

    // Moving grid.
    final grid = Paint()
      ..color = _green.withValues(alpha: 0.055)
      ..strokeWidth = 0.7;

    final horizon = size.height * 0.54;

    for (int i = -12; i <= 12; i++) {
      final bottomX = size.width / 2 + i * size.width * 0.10;

      canvas.drawLine(
        Offset(size.width / 2, horizon),
        Offset(bottomX, size.height),
        grid,
      );
    }

    for (int i = 0; i < 18; i++) {
      final p = (i / 18 + progress * 0.28) % 1;

      final y = horizon + math.pow(p, 1.7) * (size.height - horizon);

      canvas.drawLine(
        Offset(0, y.toDouble()),
        Offset(size.width, y.toDouble()),
        grid,
      );
    }

    // Rotating orbital rings.
    final center = Offset(size.width * 0.78, size.height * 0.28);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(t * 0.18);
    canvas.scale(1, 0.43);

    for (int i = 0; i < 4; i++) {
      final radius = size.shortestSide * (0.12 + i * 0.045);

      canvas.drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 0 ? 1.5 : 0.8
          ..color = _green.withValues(alpha: 0.17 - i * 0.027),
      );
    }

    canvas.restore();

    // Moving particles and streaks.
    for (int i = 0; i < 65; i++) {
      final x = (i * 137.3 + math.sin(t + i) * 25) % size.width;

      final y =
          (i * 79.7 + progress * size.height * (i.isEven ? 0.35 : -0.22)) %
          size.height;

      final radius = 0.8 + (i % 4) * 0.45;

      final opacity = 0.15 + 0.20 * (0.5 + 0.5 * math.sin(t + i));

      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = _green.withValues(alpha: opacity),
      );

      if (i % 9 == 0) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + 10, y - 17),
          Paint()
            ..color = _green.withValues(alpha: 0.12)
            ..strokeWidth = 1,
        );
      }
    }

    // Edge vignette.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.38)],
          stops: const [0.45, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _LivingBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
