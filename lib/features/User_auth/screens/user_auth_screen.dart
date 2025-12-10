import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/common/Costomtextfield.dart';
import 'package:q_flow/core/common/Custom_AuthButton.dart';
import 'package:q_flow/core/providers/role_provider.dart';
import 'package:q_flow/features/User_auth/controller/user_auth_controller.dart';
import 'package:q_flow/theme/app_theme.dart';

class UserAuthScreen extends ConsumerStatefulWidget {
  const UserAuthScreen({super.key});

  @override
  ConsumerState<UserAuthScreen> createState() => _UserAuthScreenState();
}

class _UserAuthScreenState extends ConsumerState<UserAuthScreen>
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
                SizedBox(height: 20),
                const Text(
                  'User Authentication',
                  style: TextStyle(
                    color: AppColors.foreground,
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'First you need to authenticate yourself, then only you can booking your slots ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryForeground,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'SignUp or Logine to Continue',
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
                        height: 450, // Giving the TabBarView a fixed height
                        child: TabBarView(
                          controller: _tabController,
                          children: [_buildLoginForm(), _buildSignUpForm()],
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

  /// Builds the custom segmented control for Login/Sign Up.
  Widget _buildTabSwitcher() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.background.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.success,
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

  /// Builds the form for user login.
  Widget _buildLoginForm() {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    void signIn() {
      ref
          .read(userAuthControllerProvider.notifier)
          .signInWithEmailAndPassword(
            context,
            emailController.text.trim(),
            passwordController.text.trim(),
          );
    }

    return SingleChildScrollView(
      child: Column(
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
            backgroundColor: AppColors.success,
            isLoading: ref.watch(userAuthControllerProvider),
            text: 'Continue',
            onTap: signIn,
          ),
          const SizedBox(height: 16),
          _buildInfoText(
            text:
                'Use your registered email and password to log in. If you don\'t have an account, you can create a new one by signing up.',
          ),
        ],
      ),
    );
  }

  /// Builds the form for user sign-up.
  Widget _buildSignUpForm() {
    // Controllers for the sign-up form fields
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();

    void signUp() {
      ref
          .read(userAuthControllerProvider.notifier)
          .signUpWithEmailAndPassword(
            context,
            emailController.text.trim(),
            passwordController.text.trim(),
            firstNameController.text.trim(),
            phoneController.text.trim(),
          );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Costomtextfield(
            label: 'First Name',
            hint: 'Enter your first name',
            controller: firstNameController,
          ),
          const SizedBox(height: 16),
          Costomtextfield(
            label: 'Last Name (Optional)',
            hint: 'Enter your last name',
            controller: lastNameController,
          ),
          const SizedBox(height: 16),
          Costomtextfield(
            label: 'Email Address',
            hint: 'Enter your email',
            controller: emailController,
          ),
          const SizedBox(height: 16),
          Costomtextfield(
            label: 'Phone Number',
            hint: 'Enter your phone number',
            controller: phoneController,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          Costomtextfield(
            label: 'Password',
            hint: 'Enter a password',
            controller: passwordController,
            obscureText: true,
          ),
          const SizedBox(height: 32),
          CustomAuthButton(
            withsize: Size.fromWidth(double.infinity),
            backgroundColor: AppColors.success,
            isLoading: ref.watch(userAuthControllerProvider),
            text: 'Create Account & Continue',
            onTap: signUp,
          ),
          const SizedBox(height: 16),
          _buildInfoText(
            text: 'Create a new account to start accesing our services.',
          ),
        ],
      ),
    );
  }

  /// A reusable widget for the main action button.

  /// A reusable widget for the small informational text at the bottom.
  Widget _buildInfoText({required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.background.withOpacity(0.5),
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
