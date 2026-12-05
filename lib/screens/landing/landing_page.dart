import 'dart:math' as math;
import '../../widgets/syncora_logo.dart';
import 'package:flutter/material.dart';

import '../auth/auth_screen.dart';

// Shared SYNCORA palette used by the landing page and its helper widgets.
const Color backgroundColor = Color(0xFF080B10);
const Color surfaceColor = Color(0xFF111923);
const Color accentColor = Color(0xFF00D68F);
const Color secondaryColor = Color(0xFF91A0AF);

/// SYNCORA cinematic landing page.
///
/// This file is self-contained and uses only Flutter SDK widgets.
/// Existing navigation destinations, login navigation, landing content,
/// section anchors, brand colours and responsive layouts are retained.
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sectionTransition;
  final GlobalKey _homeKey = GlobalKey();
  final GlobalKey _featuresKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _sectionTransition = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void dispose() {
    _sectionTransition.dispose();
    super.dispose();
  }

  void _openLogin() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 900),
        reverseTransitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (_, animation, secondaryAnimation) => const AuthScreen(),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubicEmphasized,
            reverseCurve: Curves.easeInOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.045, 0.015),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _scrollTo(GlobalKey key) async {
    final targetContext = key.currentContext;
    if (targetContext == null || !mounted) return;

    // A brief cinematic glass-wipe accompanies the section travel.
    _sectionTransition.forward(from: 0);
    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 1450),
      curve: Curves.easeInOutQuart,
      alignment: 0.02,
    );
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 90));
    if (mounted) await _sectionTransition.reverse();
  }

  double _horizontalPadding(double width) {
    if (width >= 1250) return 76;
    if (width >= 900) return 54;
    if (width >= 650) return 38;
    return 21;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          const Positioned.fill(child: CinematicBackdrop()),
          const Positioned.fill(
            child: IgnorePointer(child: CinematicVignette()),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  child: Column(
                    children: [
                      _buildNavigation(width),
                      _buildHero(width),
                      _buildFeatures(width),
                      _buildHowItWorks(width),
                      _buildAbout(width),
                      _buildCallToAction(width),
                      _buildFooter(),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _sectionTransition,
                builder: (context, _) {
                  final value = Curves.easeInOutCubic.transform(
                    _sectionTransition.value,
                  );
                  return Opacity(
                    opacity: (value * .62).clamp(0.0, .62).toDouble(),
                    child: Transform.translate(
                      offset: Offset((1 - value) * 70, 0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.transparent,
                              accentColor.withValues(alpha: .23),
                              const Color(0xFFB8FFE9).withValues(alpha: .12),
                              Colors.transparent,
                            ],
                            stops: const [0, .42, .55, 1],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigation(double width) {
    final mobile = width < 850;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _horizontalPadding(width),
        18,
        _horizontalPadding(width),
        10,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: mobile ? 15 : 22,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: const Color(0xCC0D151B),
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: Colors.white.withValues(alpha: .09)),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: .075),
                blurRadius: 32,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const _BrandMark(size: 34),
                  const SizedBox(width: 10),
                  const Text(
                    'SYNCORA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.5,
                    ),
                  ),
                  const Spacer(),
                  if (!mobile) ...[
                    _NavLink('Home', () => _scrollTo(_homeKey)),
                    _NavLink('Features', () => _scrollTo(_featuresKey)),
                    _NavLink('About Us', () => _scrollTo(_aboutKey)),
                    const SizedBox(width: 15),
                  ],
                  _GlowButton(
                    label: 'Sign In',
                    icon: Icons.arrow_outward_rounded,
                    onPressed: _openLogin,
                    compact: true,
                  ),
                ],
              ),
              if (mobile) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MobileNavLink(
                        'Home',
                        () => _scrollTo(_homeKey),
                      ),
                    ),
                    Expanded(
                      child: _MobileNavLink(
                        'Features',
                        () => _scrollTo(_featuresKey),
                      ),
                    ),
                    Expanded(
                      child: _MobileNavLink(
                        'About Us',
                        () => _scrollTo(_aboutKey),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(double width) {
    final wide = width >= 980;
    final titleSize = width < 390 ? 35.0 : width < 650 ? 42.0 : 58.0;
    final padding = _horizontalPadding(width);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Entrance(
          delay: 100,
          child: _Eyebrow(
            icon: Icons.auto_awesome_rounded,
            text: 'SMART BUSINESS MANAGEMENT',
          ),
        ),
        const SizedBox(height: 27),
        _Entrance(
          delay: 240,
          from: const Offset(0, .12),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'SMARTER INVENTORY.\n'),
                TextSpan(
                  text: 'BETTER BUSINESS.',
                  style: TextStyle(
                    color: accentColor,
                    shadows: [
                      Shadow(
                        color: accentColor.withValues(alpha: .45),
                        blurRadius: 25,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            style: TextStyle(
              color: Colors.white,
              fontSize: titleSize,
              height: 1.12,
              fontWeight: FontWeight.w900,
              letterSpacing: -2.1,
            ),
          ),
        ),
        const SizedBox(height: 23),
        _Entrance(
          delay: 390,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 590),
            child: Text(
              'Take control of your business operations with SYNCORA. '
              'Manage products, monitor stock levels, process customer '
              'orders and explore useful business insights — all from '
              'one connected platform.',
              style: TextStyle(
                color: Color(0xFFB7C4CC),
                fontSize: 15,
                height: 1.9,
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        _Entrance(
          delay: 520,
          child: Wrap(
            spacing: 14,
            runSpacing: 13,
            children: [
              _GlowButton(
                label: 'Get Started',
                icon: Icons.arrow_forward_rounded,
                onPressed: _openLogin,
              ),
              _OutlineGlowButton(
                label: 'Explore Features',
                onPressed: () => _scrollTo(_featuresKey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 29),
        const _Entrance(
          delay: 650,
          child: Wrap(
            spacing: 19,
            runSpacing: 12,
            children: [
              _HeroPoint(text: 'Inventory Tracking'),
              _HeroPoint(text: 'Order Management'),
              _HeroPoint(text: 'Business Insights'),
            ],
          ),
        ),
      ],
    );

    return SizedBox(
      key: _homeKey,
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          padding,
          width < 650 ? 64 : 94,
          padding,
          width < 650 ? 78 : 115,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1390),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 11, child: copy),
                    const SizedBox(width: 35),
                    const Expanded(flex: 9, child: _DashboardPreview()),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    copy,
                    const SizedBox(height: 55),
                    const _DashboardPreview(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildFeatures(double width) {
    final features = [
      (
        Icons.dashboard_customize_rounded,
        'Smart Dashboard',
        'See the operational picture without jumping between screens. Review key business figures, recent orders, stock movement, low-stock alerts and important updates from one central workspace. The dashboard helps you spot what needs attention and understand what is happening across daily operations.',
        '01',
      ),
      (
        Icons.inventory_2_rounded,
        'Product Management',
        'Build and maintain a structured product catalogue with product names, SKUs, barcodes, categories, prices, images and stock thresholds. Search and update records when details change, keep related information together and make everyday catalogue maintenance faster and more consistent.',
        '02',
      ),
      (
        Icons.swap_vert_circle_rounded,
        'Stock Management',
        'Keep quantities accurate by recording stock coming into and moving out of the business. Review movement history, monitor available units and use low-stock indicators to identify products that may need replenishment before they interrupt order fulfilment.',
        '03',
      ),
      (
        Icons.shopping_bag_rounded,
        'Order Management',
        'Create customer orders, review their items and quantities, and follow order progress through the management workflow. Inventory is updated as orders are processed, helping keep available stock aligned with sales activity and reducing the need for disconnected manual tracking.',
        '04',
      ),
      (
        Icons.groups_rounded,
        'Customer Management',
        'Keep customer details in one organized place, including contact information and related order context. Create and update customer records, find the information you need and make it easier for staff to work with consistent customer data during everyday order handling.',
        '05',
      ),
      (
        Icons.query_stats_rounded,
        'Reports & Analytics',
        'Turn day-to-day activity into information that is easier to review. Explore sales summaries, inventory movement and product performance to understand patterns, monitor business activity and support decisions with a clearer view of the information recorded in SYNCORA.',
        '06',
      ),
      (
        Icons.insights_rounded,
        'Product Forecasting',
        'Use recorded product activity and performance signals to explore estimated demand and identify items that deserve closer attention. Forecast views can help teams review possible trends, compare products and plan stock decisions with more context rather than relying only on guesswork.',
        '07',
      ),
      (
        Icons.auto_awesome_rounded,
        'Smart Reordering',
        'Review suggested replenishment opportunities using available stock, reorder thresholds and product activity. Smart reorder suggestions give teams a practical starting point for checking which items may need restocking and considering quantities before placing a supplier order.',
        '08',
      ),
      (
        Icons.manage_accounts_rounded,
        'Employee Management',
        'Create and maintain staff access with role-based permissions. Keep account administration in one place and help ensure team members can reach the tools relevant to their responsibilities, while sensitive management actions remain restricted to authorized roles.',
        '09',
      ),
    ];

    return Container(
      key: _featuresKey,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: _horizontalPadding(width),
        vertical: width < 650 ? 76 : 112,
      ),
      child: Column(
        children: [
          const _Entrance(child: _Eyebrow(text: 'POWERFUL FEATURES')),
          const SizedBox(height: 17),
          _Entrance(
            delay: 100,
            child: _SectionHeading(
              title: 'Everything Your Business Needs',
              subtitle:
                  'From everyday inventory tasks to business performance insights, '
                  'SYNCORA brings essential management tools together in one place.',
              width: width,
            ),
          ),
          const SizedBox(height: 49),
          LayoutBuilder(
  builder: (context, constraints) {
    final availableWidth = constraints.maxWidth;
    final columns = availableWidth >= 1120
        ? 3
        : availableWidth >= 680
            ? 2
            : 1;

    const spacing = 19.0;
    final cardWidth =
        (availableWidth - spacing * (columns - 1)) / columns;

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: List.generate(features.length, (index) {
        final item = features[index];

        return SizedBox(
          width: cardWidth,
          child: _Entrance(
            delay: 90 + (index % 3) * 90,
            from: Offset(0, .12 + (index % 2) * .035),
            child: _FeatureCard(
              icon: item.$1,
              title: item.$2,
              description: item.$3,
              number: item.$4,
            ),
          ),
        );
      }),
    );
  },
),
        ],
      ),
    );
  }

  Widget _buildHowItWorks(double width) {
    final steps = [
      (
        '01',
        Icons.add_box_rounded,
        'Organize Products',
        'Create a structured catalogue with product names, categories, SKUs, barcodes, pricing and other details. A clear product record gives the rest of the workflow a reliable starting point.',
      ),
      (
        '02',
        Icons.inventory_rounded,
        'Track Inventory',
        'Record stock received and stock issued, review movement history and keep available quantities visible. Low-stock indicators help bring items needing attention into focus.',
      ),
      (
        '03',
        Icons.receipt_long_rounded,
        'Manage Orders',
        'Create orders, manage their progress and keep product quantities aligned with order activity. Customer and item details stay connected to the workflow.',
      ),
      (
        '04',
        Icons.analytics_rounded,
        'Review Performance',
        'Review sales summaries, stock movement and product performance. Use reports and forecasting views to understand activity and make more informed operational plans.',
      ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: _horizontalPadding(width),
        vertical: width < 650 ? 76 : 104,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0D191B),
            Color(0xFF0B1219),
            Color(0xFF101B20),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -100,
            top: -120,
            child: _GlowOrb(size: 300, opacity: .10),
          ),
          Column(
            children: [
              const _Entrance(
                child: _Eyebrow(text: 'A SIMPLE WORKFLOW'),
              ),
              const SizedBox(height: 17),
              _Entrance(
                delay: 100,
                child: _SectionHeading(
                  title: 'One Connected Business Process',
                  subtitle:
                      'Bring everyday operations together with a clear and organized workflow.',
                  width: width,
                ),
              ),
              const SizedBox(height: 48),
              LayoutBuilder(
  builder: (context, constraints) {
    final availableWidth = constraints.maxWidth;
    final columns = availableWidth >= 1120
        ? 4
        : availableWidth >= 620
            ? 2
            : 1;

    const spacing = 17.0;
    final cardWidth =
        (availableWidth - spacing * (columns - 1)) / columns;

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: List.generate(steps.length, (index) {
        final step = steps[index];

        return SizedBox(
          width: cardWidth,
          child: _Entrance(
            delay: 100 + index * 115,
            child: _StepCard(
              number: step.$1,
              icon: step.$2,
              title: step.$3,
              description: step.$4,
            ),
          ),
        );
      }),
    );
  },
),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAbout(double width) {
    final items = [
      (
        Icons.track_changes_rounded,
        'Our Focus',
        'We focus on making everyday inventory and order activities easier to organize. SYNCORA brings product records, stock visibility and order workflows into a shared workspace, so teams can spend less time switching between disconnected records and more time managing the work in front of them.',
      ),
      (
        Icons.hub_rounded,
        'Our Approach',
        'Our approach is to connect the essential parts of business operations instead of treating products, customers, stock and orders as separate tasks. A consistent flow of information helps teams follow activity from product setup through stock handling and order processing.',
      ),
      (
        Icons.trending_up_rounded,
        'Our Goal',
        'Our goal is to give businesses a clearer view of the information they already work with. Organized records, useful reports and product insights can support better day-to-day planning while keeping the system practical for the people who use it.',
      ),
    ];

    return Container(
      key: _aboutKey,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: _horizontalPadding(width),
        vertical: width < 650 ? 78 : 112,
      ),
      child: Column(
        children: [
          const _Entrance(child: _Eyebrow(text: 'ABOUT SYNCORA')),
          const SizedBox(height: 17),
          _Entrance(
            delay: 100,
            child: _SectionHeading(
              title: 'Connecting Every Part of Your Business',
              subtitle:
                  'SYNCORA is a Smart Inventory & Order Management System designed '
                  'to simplify the way businesses organize their daily operations. '
                  'It brings product management, inventory tracking, customer records, '
                  'order processing and business reporting into one connected digital '
                  'platform.\n\nBy keeping essential business information organized '
                  'and accessible, SYNCORA aims to reduce manual effort, improve '
                  'visibility over stock and help users make more informed operational decisions.',
              width: width,
              maxWidth: 790,
            ),
          ),
          const SizedBox(height: 45),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 1050 ? 3 : 1;
              if (columns == 1) {
                return Column(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: _Entrance(
                        delay: index * 100,
                        child: _AboutCard(
                          icon: item.$1,
                          title: item.$2,
                          description: item.$3,
                        ),
                      ),
                    );
                  }),
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      child: _Entrance(
                        delay: index * 110,
                        child: _AboutCard(
                          icon: item.$1,
                          title: item.$2,
                          description: item.$3,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCallToAction(double width) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _horizontalPadding(width),
        35,
        _horizontalPadding(width),
        width < 650 ? 75 : 105,
      ),
      child: _AnimatedBorderPanel(
        radius: 28,
        padding: EdgeInsets.symmetric(
          horizontal: width < 500 ? 23 : 45,
          vertical: width < 500 ? 45 : 65,
        ),
        child: Column(
          children: [
            const _Eyebrow(text: 'READY TO GET STARTED?'),
            const SizedBox(height: 19),
            Text(
              'Take Control of Your Inventory',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: width < 400 ? 25 : 34,
                fontWeight: FontWeight.w900,
                letterSpacing: -.8,
              ),
            ),
            const SizedBox(height: 15),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 590),
              child: Text(
                'Bring your products, stock, orders and business information '
                'together with SYNCORA. Sign in to access your workspace.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFB7C4CC),
                  fontSize: 14,
                  height: 1.85,
                ),
              ),
            ),
            const SizedBox(height: 29),
            _GlowButton(
              label: 'Sign In Now',
              icon: Icons.arrow_forward_rounded,
              onPressed: _openLogin,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 39),
      decoration: const BoxDecoration(
        color: Color(0xFF05080C),
        border: Border(top: BorderSide(color: Color(0x222ADEC0))),
      ),
      child: Column(
        children: [
          const _BrandMark(size: 36),
          const SizedBox(height: 11),
          const Text(
            'SYNCORA',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 20,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Smart Inventory & Order Management System',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 17),
          const Text(
            'Organize better. Manage smarter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accentColor,
              fontSize: 12,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 23),
          const Divider(color: Color(0xFF202A34)),
          const SizedBox(height: 15),
          const Text(
            '© 2026 SYNCORA. All rights reserved.',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// CINEMATIC BACKGROUND
// -----------------------------------------------------------------------------

class CinematicBackdrop extends StatefulWidget {
  const CinematicBackdrop({super.key});

  @override
  State<CinematicBackdrop> createState() => _CinematicBackdropState();
}

class _CinematicBackdropState extends State<CinematicBackdrop>
    with TickerProviderStateMixin {
  late final AnimationController _scene;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _scene = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 34),
    )..repeat();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scene.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_scene, _pulse]),
      builder: (context, _) {
        return CustomPaint(
          painter: _CinematicPainter(
            progress: _scene.value,
            pulse: _pulse.value,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _CinematicPainter extends CustomPainter {
  final double progress;
  final double pulse;

  _CinematicPainter({required this.progress, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final t = progress * math.pi * 2;
    final w = size.width;
    final h = size.height;

    // Deep, almost-black base with a restrained emerald atmosphere.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF071014), Color(0xFF080B10), Color(0xFF10191B)],
          stops: [0, .56, 1],
        ).createShader(bounds),
    );

    // Slow-moving volumetric light pools create depth without particle noise.
    _radialGlow(canvas, Offset(w * (.76 + .035 * math.sin(t)), h * .27), w * .43,
        const Color(0xFF00D68F), .105 + pulse * .035);
    _radialGlow(canvas, Offset(w * (.17 + .025 * math.cos(t * .7)), h * .72), w * .34,
        const Color(0xFF006F63), .12 + pulse * .025);

    // Huge out-of-focus architectural ring behind the hero content.
    canvas.save();
    canvas.translate(w * (.78 + .018 * math.sin(t)), h * .34);
    canvas.rotate(-.24 + .035 * math.sin(t * .5));
    final ringRect = Rect.fromCenter(
      center: Offset.zero,
      width: w * .74,
      height: h * .86,
    );
    canvas.drawOval(
      ringRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(24, w * .035).toDouble()
        ..shader = SweepGradient(
          colors: [
            const Color(0xFF00D68F).withValues(alpha: .015),
            const Color(0xFF6DFFD0).withValues(alpha: .15),
            const Color(0xFF0B5A50).withValues(alpha: .025),
            const Color(0xFF00D68F).withValues(alpha: .12),
            const Color(0xFF00D68F).withValues(alpha: .015),
          ],
          transform: GradientRotation(t * .12),
        ).createShader(ringRect),
    );
    canvas.drawOval(
      ringRect.deflate(math.max(17, w * .027).toDouble()),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFFB7FFE9).withValues(alpha: .10),
    );
    canvas.restore();

    // Floating monolithic glass planes, rendered with perspective transforms.
    _drawGlassSlab(
      canvas,
      center: Offset(w * (.82 + .018 * math.sin(t * .8)), h * .66),
      width: w * .48,
      height: h * .20,
      rotation: -.16 + .018 * math.sin(t),
      depth: 1,
    );
    _drawGlassSlab(
      canvas,
      center: Offset(w * (.16 + .012 * math.cos(t * .65)), h * .84),
      width: w * .38,
      height: h * .13,
      rotation: .12 - .015 * math.sin(t * .8),
      depth: 2,
    );

    // Broad light shafts: soft, slow, and atmospheric rather than streaks.
    for (int i = 0; i < 3; i++) {
      final x = w * (.58 + i * .17 + .018 * math.sin(t + i));
      final beam = Path()
        ..moveTo(x - w * .035, 0)
        ..lineTo(x + w * .025, 0)
        ..lineTo(x + w * .20, h)
        ..lineTo(x + w * .07, h)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF6DFFD0).withValues(alpha: .025 + pulse * .012),
              const Color(0xFF00D68F).withValues(alpha: .008),
              Colors.transparent,
            ],
          ).createShader(Rect.fromLTWH(x - w * .04, 0, w * .25, h)),
      );
    }

    // Foreground lens bloom and restrained edge falloff.
    _radialGlow(canvas, Offset(w * (.52 + .025 * math.sin(t * .4)), h * .52),
        w * .24, const Color(0xFF00D68F), .035 + pulse * .012);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -.1),
          radius: 1.12,
          colors: [
            Colors.transparent,
            const Color(0xFF020609).withValues(alpha: .28),
            const Color(0xFF020609).withValues(alpha: .82),
          ],
          stops: const [0, .66, 1],
        ).createShader(bounds),
    );
  }

  void _radialGlow(Canvas canvas, Offset center, double radius, Color color, double alpha) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _drawGlassSlab(
    Canvas canvas, {
    required Offset center,
    required double width,
    required double height,
    required double rotation,
    required int depth,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final rect = Rect.fromCenter(center: Offset.zero, width: width, height: height);
    final radius = Radius.circular(height * .16);
    final rrect = RRect.fromRectAndRadius(rect, radius);
    final offset = Offset(width * .045, height * .12);
    final shadow = RRect.fromRectAndRadius(rect.shift(offset), radius);
    canvas.drawRRect(
      shadow,
      Paint()
        ..color = Colors.black.withValues(alpha: .32)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, height * .22),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: depth == 1
              ? [const Color(0xFF1B3836).withValues(alpha: .32), const Color(0xFF0B151A).withValues(alpha: .08)]
              : [const Color(0xFF1B2D35).withValues(alpha: .22), const Color(0xFF0A1117).withValues(alpha: .06)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFF9CFFE0).withValues(alpha: .12),
    );
    final edge = Path()
      ..moveTo(-width * .38, -height * .5)
      ..lineTo(width * .34, -height * .5);
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = const LinearGradient(
          colors: [Colors.transparent, Color(0xFF8CFFDC), Colors.transparent],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CinematicPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulse != pulse;
}

class CinematicVignette extends StatelessWidget {
  const CinematicVignette({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF080B10).withValues(alpha: .13),
            Colors.transparent,
            const Color(0xFF080B10).withValues(alpha: .55),
          ],
          stops: const [0, .48, 1],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// REUSABLE MOTION AND BRAND WIDGETS
// -----------------------------------------------------------------------------

class _Entrance extends StatefulWidget {
  final Widget child;
  final int delay;
  final Offset from;

  const _Entrance({
    required this.child,
    this.delay = 0,
    this.from = const Offset(0, .075),
  });

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curve;
    _slide = Tween<Offset>(begin: widget.from, end: Offset.zero).animate(curve);
    _scale = Tween<double>(begin: .975, end: 1).animate(curve);
    Future<void>.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => FadeTransition(
        opacity: _opacity,
        child: SlideTransition(
          position: _slide,
          child: Transform.scale(scale: _scale.value, child: child),
        ),
      ),
    );
  }
}


class _BrandMark extends StatelessWidget {
  final double size;

  const _BrandMark({this.size = 32});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 12,
      height: size + 12,
      child: Center(
        child: SyncoraLogo(
          iconSize: size,
          showText: false,
          animate: true,
        ),
      ),
    );
  }
}


class _Breathing extends StatefulWidget {
  final Widget child;
  final Duration duration;
  const _Breathing({
    required this.child,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Transform.scale(
          scale: .97 + t * .045,
          child: child,
        );
      },
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String text;
  final IconData? icon;
  const _Eyebrow({required this.text, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: .075),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: accentColor.withValues(alpha: .27)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: .08),
            blurRadius: 22,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: accentColor, size: 15),
            const SizedBox(width: 8),
          ],
          Text(
            text,
            style: const TextStyle(
              color: accentColor,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final double width;
  final double maxWidth;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.width,
    this.maxWidth = 690,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: width < 400 ? 25 : width < 650 ? 28 : 35,
            height: 1.2,
            fontWeight: FontWeight.w900,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: secondaryColor,
              fontSize: 14,
              height: 1.85,
            ),
          ),
        ),
      ],
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _NavLink(this.label, this.onTap);

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hovered = true),
        onExit: (_) => setState(() => hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: hovered
                  ? accentColor.withValues(alpha: .09)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              widget.label,
              style: TextStyle(
                color: hovered ? accentColor : Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _MobileNavLink(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: Colors.white70),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _GlowButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool compact;

  const _GlowButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.compact = false,
  });

  @override
  State<_GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<_GlowButton> {
  bool hovered = false;
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final vertical = widget.compact ? 12.0 : 17.0;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => pressed = true),
        onTapCancel: () => setState(() => pressed = false),
        onTapUp: (_) => setState(() => pressed = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: pressed ? .96 : hovered ? 1.045 : 1,
          duration: const Duration(milliseconds: 190),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 18 : 25,
              vertical: vertical,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF39F5B5), accentColor, Color(0xFF00A978)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: hovered ? .42 : .22),
                  blurRadius: hovered ? 30 : 18,
                  spreadRadius: hovered ? 2 : 0,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: const TextStyle(
                    color: Color(0xFF03120D),
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 9),
                AnimatedSlide(
                  duration: const Duration(milliseconds: 200),
                  offset: hovered ? const Offset(.16, -.12) : Offset.zero,
                  child: Icon(widget.icon, color: const Color(0xFF03120D), size: 17),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineGlowButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  const _OutlineGlowButton({required this.label, required this.onPressed});

  @override
  State<_OutlineGlowButton> createState() => _OutlineGlowButtonState();
}

class _OutlineGlowButtonState extends State<_OutlineGlowButton> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: AnimatedScale(
        scale: hovered ? 1.035 : 1,
        duration: const Duration(milliseconds: 200),
        child: OutlinedButton(
          onPressed: widget.onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(
              color: accentColor.withValues(alpha: hovered ? .8 : .35),
            ),
            backgroundColor: hovered
                ? accentColor.withValues(alpha: .08)
                : Colors.white.withValues(alpha: .025),
            padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 17),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.label, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 9),
              const Icon(Icons.arrow_downward_rounded, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPoint extends StatelessWidget {
  final String text;
  const _HeroPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle_rounded, color: accentColor, size: 16),
        const SizedBox(width: 7),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFFB9C8C9),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final double opacity;
  const _GlowOrb({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: accentColor.withValues(alpha: opacity),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: opacity),
              blurRadius: size * .55,
              spreadRadius: size * .08,
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// DASHBOARD PREVIEW
// -----------------------------------------------------------------------------

class _DashboardPreview extends StatefulWidget {
  const _DashboardPreview();

  @override
  State<_DashboardPreview> createState() => _DashboardPreviewState();
}

class _DashboardPreviewState extends State<_DashboardPreview>
    with TickerProviderStateMixin {
  late final AnimationController _float;
  late final AnimationController _chart;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _chart = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _float.dispose();
    _chart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_float, _chart]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, math.sin(_float.value * math.pi) * -9),
          child: Transform.rotate(
            angle: ( _float.value - .5) * .012,
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xE8111923),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: accentColor.withValues(alpha: .34)),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: .12),
              blurRadius: 55,
              spreadRadius: 1,
              offset: const Offset(0, 20),
            ),
            const BoxShadow(
              color: Colors.black54,
              blurRadius: 35,
              offset: Offset(0, 22),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.analytics_rounded,
                    color: accentColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BUSINESS OVERVIEW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Operational intelligence',
                        style: TextStyle(color: secondaryColor, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const _LivePill(),
              ],
            ),
            const SizedBox(height: 19),
            Row(
              children: const [
                Expanded(
                  child: _MetricTile(
                    label: 'PRODUCTS',
                    value: 1240,
                    icon: Icons.inventory_2_rounded,
                    suffix: '',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'ORDERS',
                    value: 356,
                    icon: Icons.shopping_bag_rounded,
                    suffix: '',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _RevenueTile(),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 11),
              decoration: BoxDecoration(
                color: const Color(0xFF0C151C),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withValues(alpha: .055)),
              ),
              child: Column(
                children: [
                  Row(
                    children: const [
                      Text(
                        'PERFORMANCE FLOW',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          letterSpacing: 1.3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'LIVE PREVIEW',
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 9,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  SizedBox(
                    height: 105,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: _chart,
                      builder: (context, _) => CustomPaint(
                        painter: _MiniChartPainter(_chart.value),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            const Row(
              children: [
                Icon(Icons.bolt_rounded, color: accentColor, size: 17),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your business at a glance',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, color: accentColor, size: 16),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              '* Illustrative dashboard preview',
              style: TextStyle(color: Colors.white38, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}

class _LivePill extends StatefulWidget {
  const _LivePill();

  @override
  State<_LivePill> createState() => _LivePillState();
}

class _LivePillState extends State<_LivePill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accentColor.withValues(alpha: .22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor,
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: .3 + .6 * _controller.value),
                    blurRadius: 8 + 5 * _controller.value,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'ACTIVE',
              style: TextStyle(
                color: accentColor,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: .8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final String suffix;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2A33), Color(0xFF111D26)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: .055)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 15),
              const Spacer(),
              const Icon(Icons.north_east_rounded, color: Colors.white30, size: 12),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 1900),
            curve: Curves.easeOutExpo,
            builder: (context, current, _) => Text(
              '${current.round()}$suffix',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -.7,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: secondaryColor,
              fontSize: 9,
              letterSpacing: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueTile extends StatelessWidget {
  const _RevenueTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF12392F), Color(0xFF10251F), Color(0xFF15252B)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: .19)),
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.currency_rupee_rounded, color: accentColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'REVENUE',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 9,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 82.5),
                  duration: const Duration(milliseconds: 1800),
                  curve: Curves.easeOutExpo,
                  builder: (context, value, _) => Text(
                    '₹${value.toStringAsFixed(1)}K',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Text(
            'OVERVIEW',
            style: TextStyle(
              color: accentColor,
              fontSize: 9,
              letterSpacing: .8,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  final double progress;
  _MiniChartPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const values = [.76, .66, .72, .43, .54, .31, .40, .18, .28, .10];
    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      points.add(Offset(size.width * i / (values.length - 1), size.height * values[i]));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final mid = (previous.dx + current.dx) / 2;
      path.cubicTo(mid, previous.dy, mid, current.dy, current.dx, current.dy);
    }
    final metric = path.computeMetrics().first;
    final reveal = Curves.easeInOutSine.transform(progress);
    final animatedPath = metric.extractPath(0, metric.length * reveal);

    // Faint full route gives the graph a persistent data silhouette.
    canvas.drawPath(
      path,
      Paint()
        ..color = accentColor.withValues(alpha: .15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final fillPath = Path.from(animatedPath)
      ..lineTo(size.width * reveal, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [accentColor.withValues(alpha: .24), accentColor.withValues(alpha: .005)],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      animatedPath,
      Paint()
        ..color = accentColor.withValues(alpha: .32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      animatedPath,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (reveal > .015) {
      final tangent = metric.getTangentForOffset(metric.length * reveal);
      if (tangent != null) {
        final marker = tangent.position;
        final halo = Paint()
          ..color = accentColor.withValues(alpha: .48)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11);
        canvas.drawCircle(marker, 7, halo);
        canvas.drawCircle(marker, 3.5, Paint()..color = const Color(0xFFE0FFF5));
        canvas.drawCircle(
          marker,
          7 + (1 - (progress * 2 % 1)) * 5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = accentColor.withValues(alpha: .35),
        );
      }
    }

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: .055)
      ..strokeWidth = .6;
    for (int i = 1; i <= 3; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniChartPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// -----------------------------------------------------------------------------
// INTERACTIVE FEATURE / STEP / ABOUT CARDS
// -----------------------------------------------------------------------------

class _HoverPanel extends StatefulWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? background;
  final bool glow;

  const _HoverPanel({
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = 19,
    this.background,
    this.glow = true,
  });

  @override
  State<_HoverPanel> createState() => _HoverPanelState();
}

class _HoverPanelState extends State<_HoverPanel> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()
          ..translate(0.0, hovered ? -7.0 : 0.0)
          ..scale(hovered ? 1.012 : 1.0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.background ?? surfaceColor,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(
            color: accentColor.withValues(alpha: hovered ? .48 : .12),
            width: hovered ? 1.15 : .8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: hovered ? .32 : .15),
              blurRadius: hovered ? 32 : 17,
              offset: Offset(0, hovered ? 18 : 9),
            ),
            if (widget.glow)
              BoxShadow(
                color: accentColor.withValues(alpha: hovered ? .14 : .035),
                blurRadius: hovered ? 34 : 18,
                spreadRadius: hovered ? 1 : 0,
              ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String number;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return _HoverPanel(
      padding: const EdgeInsets.all(23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconTile(icon: icon, size: 49),
              const Spacer(),
              Text(
                number,
                style: TextStyle(
                  color: accentColor.withValues(alpha: .45),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              letterSpacing: -.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              color: Color(0xFF9EADB8),
              height: 1.55,
              fontSize: 11.5,
            ),
            softWrap: true,
          ),
          const SizedBox(height: 8),
          Container(
            height: 2,
            width: 43,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: const LinearGradient(
                colors: [accentColor, Colors.transparent],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number;
  final IconData icon;
  final String title;
  final String description;

  const _StepCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return _HoverPanel(
      padding: const EdgeInsets.all(22),
      background: const Color(0xD9101B22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconTile(icon: icon, size: 43),
              const Spacer(),
              Text(
                number,
                style: const TextStyle(
                  color: accentColor,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
         Text(
  description,
  softWrap: true,
  style: const TextStyle(
    color: secondaryColor,
    fontSize: 12,
    height: 1.65,
  ),
),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _AboutCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return _HoverPanel(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconTile(icon: icon, size: 50),
          const SizedBox(height: 19),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              color: secondaryColor,
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconTile extends StatefulWidget {
  final IconData icon;
  final double size;
  const _IconTile({required this.icon, this.size = 46});

  @override
  State<_IconTile> createState() => _IconTileState();
}

class _IconTileState extends State<_IconTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, -2.5 * t),
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accentColor.withValues(alpha: .19 + .08 * t),
                  const Color(0xFF0D2824),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: accentColor.withValues(alpha: .18 + .15 * t),
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: .04 + .09 * t),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Icon(
              widget.icon,
              color: accentColor,
              size: widget.size * .49,
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedBorderPanel extends StatefulWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;

  const _AnimatedBorderPanel({
    required this.child,
    required this.padding,
    required this.radius,
  });

  @override
  State<_AnimatedBorderPanel> createState() => _AnimatedBorderPanelState();
}

class _AnimatedBorderPanelState extends State<_AnimatedBorderPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          padding: const EdgeInsets.all(1.2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: SweepGradient(
              transform: GradientRotation(t * math.pi * 2),
              colors: const [
                Color(0xFF00D68F),
                Color(0xFF174B40),
                Color(0xFF3CF4BD),
                Color(0xFF142D2B),
                Color(0xFF00D68F),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: .10 + .07 * math.sin(t * math.pi * 2).abs()),
                blurRadius: 35,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              color: const Color(0xF00D171C),
              borderRadius: BorderRadius.circular(widget.radius - 1),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF102B25), Color(0xFF0D171D), Color(0xFF142126)],
              ),
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}
