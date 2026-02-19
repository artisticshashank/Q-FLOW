import 'package:flutter/material.dart';
import 'package:q_flow/theme/app_theme.dart';
import 'package:routemaster/routemaster.dart';

// ─── Landing page accent: green (matches screenshot) ────────────────────────
const Color _green = Color(0xFF00E676);
const Color _greenDim = Color(0x2200E676);
const Color _greenGlow = Color(0x1100E676);
const Color _darkCard = Color(0xFF0C180C);
const Color _darkCard2 = Color(0xFF111F11);

// ════════════════════════════════════════════════════════════════════════════
//  LANDING SCREEN
// ════════════════════════════════════════════════════════════════════════════
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  void _go() => Routemaster.of(context).push('/roleselection');

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _Navbar(onNav: _go),
            FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  children: [
                    _HeroSection(onCta: _go),
                    _HowItWorks(onCta: _go),
                    _OrgSection(onCta: _go),
                    _CtaSection(onCta: _go),
                    _Footer(onNav: _go),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  NAVBAR
// ════════════════════════════════════════════════════════════════════════════
class _Navbar extends StatelessWidget {
  final VoidCallback onNav;
  const _Navbar({required this.onNav});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 800;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 48,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0x0AFFFFFF),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.07)),
        ),
      ),
      child: Row(
        children: [
          // ── Logo ──
          GestureDetector(
            onTap: onNav,
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: _green,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [
                      BoxShadow(
                        color: _green.withOpacity(0.4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.waves_rounded,
                      color: Colors.black, size: 18),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Q-FLOW',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (!isMobile) ...[
            _NavLink('How it Works', onNav),
            _NavLink('For Organizations', onNav),
            _NavLink('Features', onNav),
            _NavLink('Pricing', onNav),
            const SizedBox(width: 8),
          ],
          TextButton(
            onPressed: onNav,
            child: const Text('Sign In',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
          ),
          const SizedBox(width: 6),
          _GreenBtn(label: 'Get Started', onTap: onNav, small: true),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _NavLink(this.label, this.onTap);

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        child: Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 14),
        ),
      );
}

// ════════════════════════════════════════════════════════════════════════════
//  HERO SECTION
// ════════════════════════════════════════════════════════════════════════════
class _HeroSection extends StatelessWidget {
  final VoidCallback onCta;
  const _HeroSection({required this.onCta});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 900;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: isMobile ? 64 : 100,
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroText(onCta: onCta),
                const SizedBox(height: 56),
                _AnalyticsCard(),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 55, child: _HeroText(onCta: onCta)),
                const SizedBox(width: 64),
                Expanded(flex: 45, child: _AnalyticsCard()),
              ],
            ),
    );
  }
}

class _HeroText extends StatelessWidget {
  final VoidCallback onCta;
  const _HeroText({required this.onCta});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Pill badge ──
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: _greenDim,
            border: Border.all(color: _green.withOpacity(0.35)),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulseDot(),
              const SizedBox(width: 8),
              const Text(
                'REVOLUTIONIZING WAIT TIMES',
                style: TextStyle(
                  color: _green,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // ── Headline ──
        RichText(
          text: const TextSpan(
            style: TextStyle(
              color: Colors.white,
              fontSize: 54,
              fontWeight: FontWeight.w900,
              height: 1.08,
            ),
            children: [
              TextSpan(text: 'Skip the\nQueue.\n'),
              TextSpan(
                text: 'Own Your\nTime.',
                style: TextStyle(color: _green),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // ── Description ──
        const Text(
          'The ultimate queue management system for seamless\nexperiences. Experience the future of flow with\nglasmorphic precision.',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 16,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 36),

        // ── Buttons ──
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            _GreenBtn(label: 'Get Started Free', onTap: onCta),
            _OutlineBtn(
              label: 'Watch Demo',
              icon: Icons.play_circle_outline_rounded,
              onTap: onCta,
            ),
          ],
        ),
        const SizedBox(height: 32),

        // ── Social proof ──
        Row(
          children: [
            _AvatarStack(),
            const SizedBox(width: 14),
            RichText(
              text: const TextSpan(
                style: TextStyle(color: Colors.white38, fontSize: 13),
                children: [
                  TextSpan(text: 'Join '),
                  TextSpan(
                    text: '10k+ ',
                    style: TextStyle(
                        color: _green, fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: 'users waiting smarter'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AvatarStack extends StatelessWidget {
  static const _colors = [
    Color(0xFF6C63FF),
    Color(0xFFFF6584),
    Color(0xFF43CBFF),
  ];
  static const _labels = ['A', 'B', 'C'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 34,
      child: Stack(
        children: List.generate(
          3,
          (i) => Positioned(
            left: i * 22.0,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _colors[i],
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.background, width: 2.5),
              ),
              child: Center(
                child: Text(
                  _labels[i],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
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

// ─── Analytics Card ──────────────────────────────────────────────────────────
class _AnalyticsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _darkCard,
              borderRadius: BorderRadius.circular(22),
              border:
                  Border.all(color: _green.withOpacity(0.14)),
              boxShadow: [
                BoxShadow(
                  color: _green.withOpacity(0.06),
                  blurRadius: 48,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Live Flow Analytics',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _greenDim,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _PulseDot(size: 6),
                          const SizedBox(width: 6),
                          const Text(
                            'Active Now: 1,248',
                            style: TextStyle(
                              color: _green,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                // Bar chart
                const SizedBox(
                  height: 130,
                  child: _BarChart(),
                ),
              ],
            ),
          ),

          // Floating stat badge
          Positioned(
            bottom: -24,
            left: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 13),
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _green.withOpacity(0.45),
                    blurRadius: 24,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'AVG. WAIT REDUCTION',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '-84%',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart();

  static const _values = [
    0.38, 0.60, 0.50, 0.80, 0.55, 0.90, 0.70, 1.0, 0.82
  ];
  static const _lit = [
    false, false, true, false, false, false, true, false, false
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        _values.length,
        (i) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(
              height: 130 * _values[i],
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                color: _lit[i] ? _green : const Color(0xFF1A3A1A),
                boxShadow: _lit[i]
                    ? [
                        BoxShadow(
                          color: _green.withOpacity(0.35),
                          blurRadius: 10,
                        )
                      ]
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  HOW IT WORKS
// ════════════════════════════════════════════════════════════════════════════
class _HowItWorks extends StatelessWidget {
  final VoidCallback onCta;
  const _HowItWorks({required this.onCta});

  static const _steps = [
    (
      Icons.search_rounded,
      'Discover',
      'Find nearby services and businesses instantly from your device. Real-time availability at your fingertips.'
    ),
    (
      Icons.calendar_today_rounded,
      'Book',
      'Reserve your spot in the digital queue without standing in line. Get a clear estimate of your wait time.'
    ),
    (
      Icons.qr_code_scanner_rounded,
      'Check-in',
      'Arrive at your scheduled time and get served immediately. No friction, no stress, just pure flow.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 88,
      ),
      child: Column(
        children: [
          // Section heading
          const Text(
            'How it Works',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Discover, Book, and Check-in with ease using our intuitive\nplatform designed for your pace.',
            textAlign: TextAlign.center,
            style:
                TextStyle(color: Colors.white38, fontSize: 16, height: 1.7),
          ),
          const SizedBox(height: 60),

          // Cards
          isMobile
              ? Column(
                  children: _steps
                      .map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _StepCard(
                              icon: s.$1,
                              title: s.$2,
                              description: s.$3,
                              onTap: onCta,
                            ),
                          ))
                      .toList(),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _steps
                      .map(
                        (s) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10),
                            child: _StepCard(
                              icon: s.$1,
                              title: s.$2,
                              description: s.$3,
                              onTap: onCta,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ],
      ),
    );
  }
}

class _StepCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  const _StepCard(
      {required this.icon,
      required this.title,
      required this.description,
      required this.onTap});

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: _hovered ? _darkCard2 : _darkCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered
                  ? _green.withOpacity(0.3)
                  : _green.withOpacity(0.07),
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: _green.withOpacity(0.08),
                      blurRadius: 30,
                    )
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _greenDim,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(widget.icon, color: _green, size: 24),
              ),
              const SizedBox(height: 20),
              Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.description,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 14,
                  height: 1.65,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  ORGANISATION SECTION
// ════════════════════════════════════════════════════════════════════════════
class _OrgSection extends StatelessWidget {
  final VoidCallback onCta;
  const _OrgSection({required this.onCta});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    return Container(
      color: const Color(0xFF050F05),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 88,
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DashboardMockup(),
                const SizedBox(height: 56),
                _OrgFeatures(onCta: onCta),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 48, child: _DashboardMockup()),
                const SizedBox(width: 80),
                Expanded(flex: 52, child: _OrgFeatures(onCta: onCta)),
              ],
            ),
    );
  }
}

class _DashboardMockup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _darkCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _green.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row
          Row(
            children: [
              Expanded(child: _MockTile(
                icon: Icons.bar_chart_rounded,
                title: 'Real-time Data',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: 0.91,
                        backgroundColor: const Color(0xFF2A2A2A),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(_green),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text('Optimization Score: 91%',
                        style: TextStyle(
                            color: Colors.white38, fontSize: 11)),
                  ],
                ),
              )),
              const SizedBox(width: 12),
              Expanded(child: _MockTile(
                icon: Icons.people_alt_rounded,
                title: 'Team Control',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(
                        3,
                        (i) => Container(
                          margin: const EdgeInsets.only(right: 6),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: [
                              const Color(0xFF6C63FF),
                              const Color(0xFFFF6584),
                              const Color(0xFF43CBFF),
                            ][i],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text('4 Staff Online',
                        style: TextStyle(
                            color: _green,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              )),
            ],
          ),
          const SizedBox(height: 12),
          // Growth insights
          _MockTile(
            icon: Icons.trending_up_rounded,
            title: 'Growth Insights',
            badge: '+12.4% this week',
            child: const SizedBox(
              height: 54,
              child: _MiniBarChart(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MockTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? badge;
  final Widget child;
  const _MockTile(
      {required this.icon,
      required this.title,
      this.badge,
      required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF162516),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _green.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: _green, size: 16),
                  const SizedBox(width: 7),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _greenDim,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: _green,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MiniBarChart extends StatelessWidget {
  const _MiniBarChart();
  static const _vals = [
    0.3, 0.5, 0.4, 0.7, 0.55, 0.8, 0.65, 0.9, 0.75, 0.85, 0.95, 1.0
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        _vals.length,
        (i) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Container(
              height: 54 * _vals[i],
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: i >= _vals.length - 3
                    ? _green.withOpacity(0.75)
                    : const Color(0xFF2A4A2A),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrgFeatures extends StatelessWidget {
  final VoidCallback onCta;
  const _OrgFeatures({required this.onCta});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
            children: [
              TextSpan(text: 'Empower Your\n'),
              TextSpan(text: 'Organization'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Take control of customer flow and optimize your operational efficiency with our enterprise-grade management suite.',
          style:
              TextStyle(color: Colors.white38, fontSize: 16, height: 1.7),
        ),
        const SizedBox(height: 36),
        _FeatureRow(
          icon: Icons.dashboard_rounded,
          title: 'Manage',
          desc:
              'Comprehensive dashboard for live queue monitoring and control.',
        ),
        const SizedBox(height: 22),
        _FeatureRow(
          icon: Icons.qr_code_scanner_rounded,
          title: 'Scan',
          desc:
              'Instantly verify customers with rapid QR code processing.',
        ),
        const SizedBox(height: 22),
        _FeatureRow(
          icon: Icons.trending_up_rounded,
          title: 'Grow',
          desc:
              'Leverage advanced analytics to optimize throughput and satisfaction.',
        ),
        const SizedBox(height: 44),
        _GreenBtn(label: 'Explore B2B Solutions  →', onTap: onCta),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _FeatureRow(
      {required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _greenDim,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _green, size: 18),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  CTA SECTION
// ════════════════════════════════════════════════════════════════════════════
class _CtaSection extends StatelessWidget {
  final VoidCallback onCta;
  const _CtaSection({required this.onCta});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 88,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 28 : 80,
          vertical: 72,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          color: const Color(0xFF050F05),
          border: Border.all(color: _green.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: _green.withOpacity(0.04),
              blurRadius: 60,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Column(
          children: [
            const Text(
              'Ready to transform the\nway your customers wait?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 38,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Join thousands of organizations worldwide that trust Q-Flow\nfor their queue management.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white38, fontSize: 16, height: 1.7),
            ),
            const SizedBox(height: 40),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _GreenBtn(label: 'Start Your Free Trial', onTap: onCta),
                _OutlineBtn(label: 'Contact Sales', onTap: onCta),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  FOOTER
// ════════════════════════════════════════════════════════════════════════════
class _Footer extends StatelessWidget {
  final VoidCallback onNav;
  const _Footer({required this.onNav});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: 56,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.07)),
        ),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FooterBrand(),
                const SizedBox(height: 40),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: _FooterLinks(
                            'Product',
                            [
                              'How it Works',
                              'For Organizations',
                              'Pricing Plans',
                              'Case Studies',
                            ],
                            onNav)),
                    Expanded(
                        child: _FooterLinks(
                            'Legal',
                            [
                              'Privacy Policy',
                              'Terms of Service',
                              'Security',
                              'Compliance',
                            ],
                            onNav)),
                  ],
                ),
                const SizedBox(height: 36),
                const Divider(color: Color(0xFF1A1A1A)),
                const SizedBox(height: 20),
                _FooterBottom(isMobile: true),
              ],
            )
          : Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _FooterBrand()),
                    Expanded(
                        flex: 2,
                        child: _FooterLinks(
                            'Product',
                            [
                              'How it Works',
                              'For Organizations',
                              'Pricing Plans',
                              'Case Studies',
                            ],
                            onNav)),
                    Expanded(
                        flex: 2,
                        child: _FooterLinks(
                            'Legal',
                            [
                              'Privacy Policy',
                              'Terms of Service',
                              'Security',
                              'Compliance',
                            ],
                            onNav)),
                  ],
                ),
                const SizedBox(height: 48),
                const Divider(color: Color(0xFF1A1A1A)),
                const SizedBox(height: 24),
                _FooterBottom(isMobile: false),
              ],
            ),
    );
  }
}

class _FooterBrand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(Icons.waves_rounded,
                  color: Colors.black, size: 16),
            ),
            const SizedBox(width: 9),
            const Text(
              'Q-FLOW',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                fontSize: 15,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Redefining the digital waiting experience\nthrough innovative flow technology and\nelegant design. Built for humans,\noptimized for speed.',
          style: TextStyle(
              color: Colors.white30, fontSize: 13, height: 1.75),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _SocialBtn(Icons.language_rounded),
            const SizedBox(width: 10),
            _SocialBtn(Icons.alternate_email_rounded),
            const SizedBox(width: 10),
            _SocialBtn(Icons.connect_without_contact_rounded),
          ],
        ),
      ],
    );
  }
}

class _SocialBtn extends StatelessWidget {
  final IconData icon;
  const _SocialBtn(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white12),
      ),
      child: Icon(icon, color: Colors.white30, size: 16),
    );
  }
}

class _FooterLinks extends StatelessWidget {
  final String title;
  final List<String> links;
  final VoidCallback onNav;
  const _FooterLinks(this.title, this.links, this.onNav);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 18),
        ...links.map(
          (l) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: onNav,
              child: Text(
                l,
                style: const TextStyle(
                    color: Colors.white30, fontSize: 13, height: 1.4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterBottom extends StatelessWidget {
  final bool isMobile;
  const _FooterBottom({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final left = const Text(
      '© 2024 Q-Flow Technologies Inc. All rights reserved.',
      style: TextStyle(color: Colors.white24, fontSize: 12),
    );
    final right = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PulseDot(size: 6),
        const SizedBox(width: 6),
        const Text('Status: Systems Operational',
            style: TextStyle(color: Colors.white30, fontSize: 12)),
        const SizedBox(width: 18),
        _PulseDot(size: 6),
        const SizedBox(width: 6),
        const Text('Live Global Flow',
            style: TextStyle(color: Colors.white30, fontSize: 12)),
      ],
    );

    return isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [left, const SizedBox(height: 12), right],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [left, right],
          );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  SHARED PRIMITIVES
// ════════════════════════════════════════════════════════════════════════════

/// Glowing green dot
class _PulseDot extends StatelessWidget {
  final double size;
  const _PulseDot({this.size = 7});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _green,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: _green.withOpacity(0.7), blurRadius: size * 1.2),
        ],
      ),
    );
  }
}

/// Primary green CTA button with glow
class _GreenBtn extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool small;
  const _GreenBtn(
      {required this.label, required this.onTap, this.small = false});

  @override
  State<_GreenBtn> createState() => _GreenBtnState();
}

class _GreenBtnState extends State<_GreenBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.symmetric(
            horizontal: widget.small ? 18 : 28,
            vertical: widget.small ? 10 : 15,
          ),
          decoration: BoxDecoration(
            color: _hovered ? const Color(0xFF00FF8A) : _green,
            borderRadius: BorderRadius.circular(11),
            boxShadow: [
              BoxShadow(
                color: _green.withOpacity(_hovered ? 0.55 : 0.35),
                blurRadius: _hovered ? 22 : 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w800,
              fontSize: widget.small ? 13 : 15,
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary outline button
class _OutlineBtn extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  const _OutlineBtn(
      {required this.label, this.icon, required this.onTap});

  @override
  State<_OutlineBtn> createState() => _OutlineBtnState();
}

class _OutlineBtnState extends State<_OutlineBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: _hovered ? Colors.white54 : Colors.white24,
            ),
            color: _hovered
                ? Colors.white.withOpacity(0.05)
                : Colors.transparent,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon,
                    color: _hovered ? Colors.white : Colors.white60,
                    size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  color: _hovered ? Colors.white : Colors.white60,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
