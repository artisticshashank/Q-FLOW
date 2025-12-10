import 'package:flutter/material.dart';
import 'package:q_flow/core/constants/constants.dart';
import 'package:q_flow/theme/app_theme.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/providers/role_provider.dart';

class RoleselectionScreen extends ConsumerWidget {
  const RoleselectionScreen({super.key});

  void navigatetoUserAuthscreen(BuildContext context, WidgetRef ref) {
    ref.read(selectedRoleProvider.notifier).state = AppRole.user;
  }

  void navigatetoAdminAuthscreen(BuildContext context, WidgetRef ref) {
    ref.read(selectedRoleProvider.notifier).state = AppRole.orgAdmin;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const double breakpoint = 600.0;
    return Scaffold(
      backgroundColor: AppColors.background, // Dark background color
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Header section with logo and title
                    _buildHeader(),
                    const SizedBox(height: 16),
                    // Welcome text
                    const Text(
                      'Welcome to Q-FLOW',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.foreground,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Please select your role to access the appropriate features and services',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > breakpoint) {
                          // Web layout
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildRoleCard(
                                  icon: Icons.shield_outlined,
                                  title: 'Administrator',
                                  description:
                                      'Access admin panel, manage bookings, and oversee operations',
                                  tags: ['Admin access', 'Manage users'],
                                  backgroundColor: AppColors.accent.withOpacity(
                                    0.4,
                                  ),
                                  iconColor: AppColors.accent,
                                  onTap: () {
                                    navigatetoAdminAuthscreen(context, ref);
                                  },
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: _buildRoleCard(
                                  icon: Icons.person_outline,
                                  title: 'User',
                                  description:
                                      'Book meals, reserve computer slots, and manage your bookings',
                                  tags: ['User portal', 'Book services'],
                                  backgroundColor: AppColors.success
                                      .withOpacity(0.4), // Dark green
                                  iconColor: AppColors.success,
                                  onTap: () {
                                    navigatetoUserAuthscreen(context, ref);
                                  },
                                ),
                              ),
                            ],
                          );
                        } else {
                          // Mobile layout
                          return Column(
                            children: [
                              _buildRoleCard(
                                icon: Icons.shield_outlined,
                                title: 'Administrator',
                                description:
                                    'Access admin panel, manage bookings, and oversee operations',
                                tags: ['Admin access', 'Manage users'],
                                backgroundColor: AppColors.accent.withOpacity(
                                  0.4,
                                ),
                                iconColor: AppColors.accent,
                                onTap: () {
                                  navigatetoAdminAuthscreen(context, ref);
                                },
                              ),
                              const SizedBox(height: 20),
                              _buildRoleCard(
                                icon: Icons.person_outline,
                                title: 'User',
                                description:
                                    'Book meals, reserve computer slots, and manage your bookings',
                                tags: ['User portal', 'Book services'],
                                backgroundColor: AppColors.success.withOpacity(
                                  0.4,
                                ), // Dark green
                                iconColor: AppColors.success,
                                onTap: () {
                                  navigatetoUserAuthscreen(context, ref);
                                },
                              ),
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    // Final prompt text
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.swap_horiz,
                          color: AppColors.mutedForeground,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Choose your role to get started',
                          style: TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the header with the logo and app name.
  Widget _buildHeader() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 100,
            width: 100,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              clipBehavior: Clip.hardEdge,
              child: Image(
                image: AssetImage(Constants.logo),
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Q-FLOW',
            style: TextStyle(
              color: AppColors.foreground,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// A reusable widget function to build the role selection cards.

  Widget _buildRoleCard({
    required IconData icon,
    required String title,
    required String description,
    required List<String> tags,
    required Color backgroundColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    // Icon on the left
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(icon, color: iconColor, size: 28),
                    ),
                    const SizedBox(width: 16),
                    // Text content in the middle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            description,
                            style: const TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTag(
                                  tags[0],
                                  Icons.admin_panel_settings_outlined,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildTag(
                                  tags[1],
                                  Icons.person_add_alt_1_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                    // Arrow icon on the right
                    const Icon(
                      Icons.arrow_forward,
                      color: AppColors.foreground,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: -1,
            left: 0,
            right: 0,
            child: Container(
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.background.withOpacity(0.7),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A helper widget to build the small tags inside the role cards.
  Widget _buildTag(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.mutedForeground, size: 14),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
