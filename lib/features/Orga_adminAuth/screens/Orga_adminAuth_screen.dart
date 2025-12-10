import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/providers/role_provider.dart';

import 'package:q_flow/features/Orga_adminAuth/controller/Orga_adminAuth_controller.dart';
import 'package:q_flow/features/Orga_adminAuth/screens/organization_signup_wizard.dart';
import 'package:q_flow/core/common/Costomtextfield.dart';
import 'package:q_flow/core/common/Custom_AuthButton.dart';
import 'package:q_flow/theme/app_theme.dart';

class OrgaAdminAuthScreen extends ConsumerStatefulWidget {
  const OrgaAdminAuthScreen({super.key});

  @override
  ConsumerState<OrgaAdminAuthScreen> createState() =>
      _OrgaAdminAuthScreenState();
}

class _OrgaAdminAuthScreenState extends ConsumerState<OrgaAdminAuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.foreground),
          onPressed: () => ref
              .watch(selectedRoleProvider.notifier)
              .update((state) => state = AppRole.none),
        ),
        title: const Text(
          'Back',
          style: TextStyle(
            color: AppColors.foreground,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Organization Admin',
                  style: TextStyle(
                    color: AppColors.foreground,
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Authenticate as an organization admin to manage your organization and bookings.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.mutedForeground, fontSize: 14),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Sign Up or Login to Continue',
                        style: TextStyle(
                          color: AppColors.foreground,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildTabSwitcher(),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 450,
                        child: TabBarView(
                          controller: _tabController,
                          children: [LoginForm(), SignUpRedirect()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(10),
        ),
        labelColor: AppColors.foreground,
        unselectedLabelColor: AppColors.foreground,
        tabs: const [
          Tab(text: 'Login'),
          Tab(text: 'Sign Up'),
        ],
      ),
    );
  }
}

class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _login() {
    ref
        .read(orgaAdminAuthControllerProvider.notifier)
        .logIn(
          context: context,
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(orgaAdminAuthControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Costomtextfield(
          label: 'Email Address',
          hint: 'Enter your email',
          controller: emailController,
        ),
        const SizedBox(height: 16),
        Costomtextfield(
          label: 'Password',
          hint: 'Enter your password',
          obscureText: true,
          controller: passwordController,
        ),
        const SizedBox(height: 32),
        CustomAuthButton(
          withsize: Size.fromWidth(double.infinity),
          backgroundColor: AppColors.accent,
          isLoading: isLoading,
          text: 'Continue',
          onTap: _login,
        ),
        const SizedBox(height: 16),
        _buildInfoText(
          text:
              'Use your admin email and password to log in. If you don\'t have an account, you can create a new one by signing up.',
        ),
      ],
    );
  }

  Widget _buildInfoText({required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.mutedForeground, fontSize: 13),
      ),
    );
  }
}

class SignUpRedirect extends StatelessWidget {
  const SignUpRedirect({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Register your Organization',
          style: TextStyle(
            color: AppColors.foreground,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'New to Q-Flow? Register your organization to get started.',
          style: TextStyle(color: AppColors.mutedForeground, fontSize: 14),
        ),
        const SizedBox(height: 32),
        CustomAuthButton(
          withsize: Size.fromWidth(double.infinity),
          backgroundColor: AppColors.accent,
          isLoading: false,
          text: 'Start Registration',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const OrganizationSignUpWizard(),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _buildInfoText(
          text: 'Create a new organization account to manage your services.',
        ),
      ],
    );
  }

  Widget _buildInfoText({required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.mutedForeground, fontSize: 13),
      ),
    );
  }
}