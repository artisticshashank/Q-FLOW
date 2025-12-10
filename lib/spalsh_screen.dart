import 'package:flutter/material.dart';
import 'package:q_flow/core/constants/constants.dart';

import 'package:q_flow/theme/app_theme.dart';
import 'package:routemaster/routemaster.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Controller to manage the animation's lifecycle.
  late AnimationController _animationController;
  // Animation to drive the scale transition.
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true); // This makes the animation loop back and forth.

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Routemaster.of(context).push('/roleselection');
      },
      child: Scaffold(
        backgroundColor:
            AppColors.background, // A very dark grey, near black
        body: SafeArea(
          child: Stack(
            children: [
              // Main centered content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 3),
                    _buildLogo(),
                    const SizedBox(height: 24),
                    const Text(
                      'Q-FLOW',
                      style: TextStyle(
                        color: AppColors.foreground,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Book your slot and skip the line. Your time is valuable \n spend it wisely, not waiting.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const Spacer(flex: 3),
                    _buildTapIndicator(),
                    const Spacer(flex: 3),
                  ],
                ),
              ),
              // Footer text at the bottom
              const Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    'Powered by Q-FLOW Technology',
                    style: TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the main logo widget with the glowing effect and status dot.
  Widget _buildLogo() {
    return Stack(
      clipBehavior: Clip.none, // Allows the green dot to be positioned outside
      children: [
        // The main logo container with gradient and shadow
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),

            boxShadow: [
              // UPDATED SHADOW: A subtle, diffused blueish-white glow
              BoxShadow(
                color: AppColors.accent.withOpacity(
                  0.12,
                ), // A subtle, baby blue glow
                blurRadius: 35,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Center(
            // Placeholder for the actual 'Q-Flow' logo
            child: ClipRRect(
              borderRadius: BorderRadius.circular(48.0),
              clipBehavior: Clip.hardEdge,
              child: Image(
                image: AssetImage(Constants.logo),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),

        // The green status dot
        Positioned(
          top: -5,
          right: 10,
          // The ScaleTransition widget animates the size of its child.
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.success, // A vibrant green
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success,
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the "Tap anywhere to continue" indicator.
  Widget _buildTapIndicator() {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF505050), width: 1.5),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Tap anywhere to continue',
          style: TextStyle(color: AppColors.mutedForeground, fontSize: 14),
        ),
      ],
    );
  }
}