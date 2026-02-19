import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/providers/role_provider.dart';
import 'package:q_flow/theme/app_theme.dart';
import 'package:routemaster/routemaster.dart';

// ── Design tokens (match landing page green palette) ─────────────────────────
const Color _green = Color(0xFF00E676);
const Color _greenDim = Color(0x1A00E676);
const Color _cardBg = Color(0xFF0A160A);
const Color _cardBorder = Color(0x2200E676);

class RoleselectionScreen extends ConsumerWidget {
  const RoleselectionScreen({super.key});

  void _selectUser(BuildContext context, WidgetRef ref) {
    ref.read(selectedRoleProvider.notifier).state = AppRole.user;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Routemaster.of(context).replace('/');
    });
  }

  void _selectAdmin(BuildContext context, WidgetRef ref) {
    ref.read(selectedRoleProvider.notifier).state = AppRole.orgAdmin;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Routemaster.of(context).replace('/');
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 720;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Scrollable body ──────────────────────────────────────────────
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 20 : 48,
                    vertical: 40,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      children: [
                        // ── Logo + title ─────────────────────────────────────
                        _buildHeader(),
                        const SizedBox(height: 40),

                        // ── Cards ────────────────────────────────────────────
                        isMobile
                            ? Column(
                                children: [
                                  _RoleCard(
                                    icon: Icons.admin_panel_settings_rounded,
                                    title: 'Administrator',
                                    description:
                                        'Oversee system operations, configure services, and validate entries via QR code scanning. Take control of the entire queue management ecosystem.',
                                    features: const [
                                      'Manage Services & Staff',
                                      'Scan & Validate QR Codes',
                                      'Real-time Analytics Dashboard',
                                    ],
                                    buttonLabel: 'Select Administrator',
                                    onTap: () => _selectAdmin(context, ref),
                                  ),
                                  const SizedBox(height: 20),
                                  _RoleCard(
                                    icon: Icons.person_search_rounded,
                                    title: 'User',
                                    description:
                                        'Browse available time slots, schedule new appointments, and track your personal booking history effortlessly through a clean interface.',
                                    features: const [
                                      'Book Instant Time Slots',
                                      'Manage Personal Bookings',
                                      'Receive Smart Notifications',
                                    ],
                                    buttonLabel: 'Select User',
                                    onTap: () => _selectUser(context, ref),
                                  ),
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _RoleCard(
                                      icon:
                                          Icons.admin_panel_settings_rounded,
                                      title: 'Administrator',
                                      description:
                                          'Oversee system operations, configure services, and validate entries via QR code scanning. Take control of the entire queue management ecosystem.',
                                      features: const [
                                        'Manage Services & Staff',
                                        'Scan & Validate QR Codes',
                                        'Real-time Analytics Dashboard',
                                      ],
                                      buttonLabel: 'Select Administrator',
                                      onTap: () => _selectAdmin(context, ref),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: _RoleCard(
                                      icon: Icons.person_search_rounded,
                                      title: 'User',
                                      description:
                                          'Browse available time slots, schedule new appointments, and track your personal booking history effortlessly through a clean interface.',
                                      features: const [
                                        'Book Instant Time Slots',
                                        'Manage Personal Bookings',
                                        'Receive Smart Notifications',
                                      ],
                                      buttonLabel: 'Select User',
                                      onTap: () => _selectUser(context, ref),
                                    ),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Footer ───────────────────────────────────────────────────────
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _green.withOpacity(0.35),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Icon(Icons.qr_code_2_rounded,
                  color: Colors.black, size: 26),
            ),
            const SizedBox(width: 12),
            const Text(
              'Q-Flow',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Heading
        const Text(
          'Select Your Role',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Choose how you want to use Q-Flow today to get\nstarted with your workspace.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white38,
            fontSize: 16,
            height: 1.65,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 24),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.06)),
        ),
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: const [
              _FooterLink('Privacy Policy'),
              _FooterLink('Terms of Service'),
              _FooterLink('Help Center'),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '© 2024 Q-Flow Technologies Inc. All rights reserved.',
            style: TextStyle(color: Colors.white24, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  ROLE CARD
// ════════════════════════════════════════════════════════════════════════════
class _RoleCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final List<String> features;
  final String buttonLabel;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.features,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _hovered
                ? _green.withOpacity(0.35)
                : _cardBorder,
            width: 1.5,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: _green.withOpacity(0.07),
                    blurRadius: 40,
                    spreadRadius: 4,
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Icon ──────────────────────────────────────────────────────
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: _greenDim,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(widget.icon, color: _green, size: 26),
            ),
            const SizedBox(height: 22),

            // ── Title ─────────────────────────────────────────────────────
            Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            // ── Description ───────────────────────────────────────────────
            Text(
              widget.description,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 14,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 24),

            // ── Feature list ──────────────────────────────────────────────
            ...widget.features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: _greenDim,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: _green,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      f,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── CTA Button ────────────────────────────────────────────────
            _GreenButton(
              label: widget.buttonLabel,
              onTap: widget.onTap,
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  GREEN BUTTON
// ════════════════════════════════════════════════════════════════════════════
class _GreenButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _GreenButton({required this.label, required this.onTap});

  @override
  State<_GreenButton> createState() => _GreenButtonState();
}

class _GreenButtonState extends State<_GreenButton> {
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
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: _hovered ? const Color(0xFF00FF8A) : _green,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: _green.withOpacity(_hovered ? 0.5 : 0.28),
                blurRadius: _hovered ? 20 : 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.black, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Footer link ──────────────────────────────────────────────────────────────
class _FooterLink extends StatelessWidget {
  final String label;
  const _FooterLink(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Colors.white30,
        fontSize: 13,
      ),
    );
  }
}
