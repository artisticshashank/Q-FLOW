import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/constants/organization_categories.dart';
import 'package:q_flow/core/utils.dart';

import 'package:q_flow/features/Orga_adminAuth/controller/Orga_adminAuth_controller.dart';
import 'package:q_flow/core/common/Costomtextfield.dart';
import 'package:q_flow/core/common/Custom_AuthButton.dart';
import 'package:q_flow/theme/app_theme.dart';

class OrganizationSignUpWizard extends ConsumerStatefulWidget {
  const OrganizationSignUpWizard({super.key});

  @override
  ConsumerState<OrganizationSignUpWizard> createState() =>
      _OrganizationSignUpWizardState();
}

class _OrganizationSignUpWizardState
    extends ConsumerState<OrganizationSignUpWizard> {
  final _pageController = PageController();
  final _adminFormKey = GlobalKey<FormState>();
  final _orgFormKey = GlobalKey<FormState>();
  final _addressFormKey = GlobalKey<FormState>();

  // Admin Details
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Organization Details
  final _orgNameController = TextEditingController();
  final _orgDescriptionController = TextEditingController();
  String? _selectedCategory;

  final _orgEmailController = TextEditingController();
  final _orgPhoneController = TextEditingController();

  // Address Details
  final _street1Controller = TextEditingController();
  final _street2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _countryController = TextEditingController();

  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _orgNameController.dispose();
    _orgDescriptionController.dispose();

    _orgEmailController.dispose();
    _orgPhoneController.dispose();
    _street1Controller.dispose();
    _street2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _nextPage() {
    // Validate current form before proceeding
    if (_currentPage == 0 && !_adminFormKey.currentState!.validate()) return;
    if (_currentPage == 1 && !_orgFormKey.currentState!.validate()) return;

    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _register() {
    if (!_addressFormKey.currentState!.validate()) {
      return showSnackBar(context, "Please fill in all fields");
    } else {
      ref
          .read(orgaAdminAuthControllerProvider.notifier)
          .signUp(
            context: context,
            firstName: _firstNameController.text,
            lastName: _lastNameController.text,
            workEmail: _emailController.text,
            password: _passwordController.text,
            organizationName: _orgNameController.text,
            organizationDescription: _orgDescriptionController.text,
            organizationCategory: _selectedCategory!,
            publicContactEmail: _orgEmailController.text,
            publicContactPhone: _orgPhoneController.text,
            streetLine1: _street1Controller.text,
            streetLine2: _street2Controller.text,
            city: _cityController.text,
            stateName: _stateController.text,
            postalCode: _postalCodeController.text,
            country: _countryController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(orgaAdminAuthControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.foreground),
          onPressed: () => Navigator.of(context).pop(),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              'Organization Registration',
              style: TextStyle(
                color: AppColors.foreground,
                fontSize: 25,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Register your organization to start managing your services and bookings.',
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
              child: SizedBox(
                height: 500,
                child: PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _AdminDetailsStep(
                      formKey: _adminFormKey,
                      firstNameController: _firstNameController,
                      lastNameController: _lastNameController,
                      emailController: _emailController,
                      passwordController: _passwordController,
                    ),
                    _OrganizationDetailsStep(
                      formKey: _orgFormKey,
                      nameController: _orgNameController,
                      descriptionController: _orgDescriptionController,
                      onCategorySelected: (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                      categories: OrganizationCategories.categories,
                      emailController: _orgEmailController,
                      phoneController: _orgPhoneController,
                    ),
                    _AddressDetailsStep(
                      formKey: _addressFormKey,
                      street1Controller: _street1Controller,
                      street2Controller: _street2Controller,
                      cityController: _cityController,
                      stateController: _stateController,
                      postalCodeController: _postalCodeController,
                      countryController: _countryController,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (_currentPage > 0)
              Flexible(
                flex: 0,
                child: CustomAuthButton(
                  withsize: Size.fromWidth(double.maxFinite),
                  backgroundColor: AppColors.accent,
                  isLoading: false,
                  text: 'Back',
                  onTap: _previousPage,
                ),
              ),
            if (_currentPage == 0) const SizedBox(width: 8),
            Expanded(
              child: CustomAuthButton(
                withsize: Size.fromWidth(double.maxFinite),
                backgroundColor: AppColors.accent,
                isLoading: isLoading,
                text: _currentPage == 2 ? 'Register' : 'Next',
                onTap: isLoading
                    ? () {}
                    : (_currentPage == 2 ? _register : _nextPage),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Step 1: Admin Details
class _AdminDetailsStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;

  const _AdminDetailsStep({
    required this.formKey,
    required this.firstNameController,
    required this.lastNameController,
    required this.emailController,
    required this.passwordController,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Admin Account',
            style: TextStyle(
              color: AppColors.foreground,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Costomtextfield(
            label: 'First Name',
            hint: 'Enter your first name',
            controller: firstNameController,
          ),
          const SizedBox(height: 16),
          Costomtextfield(
            label: 'Last Name',
            hint: 'Enter your last name',
            controller: lastNameController,
          ),
          const SizedBox(height: 16),
          Costomtextfield(
            label: 'Work Email',
            hint: 'Enter your work email',
            controller: emailController,
          ),
          const SizedBox(height: 16),
          Costomtextfield(
            label: 'Password',
            hint: 'Enter a password',
            controller: passwordController,
            obscureText: true,
          ),
        ],
      ),
    );
  }
}

// Step 2: Organization Details
class _OrganizationDetailsStep extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final ValueSetter<String?> onCategorySelected;
  final List<String> categories;
  final TextEditingController emailController;
  final TextEditingController phoneController;

  const _OrganizationDetailsStep({
    required this.formKey,
    required this.nameController,
    required this.descriptionController,
    required this.onCategorySelected,
    required this.categories,
    required this.emailController,
    required this.phoneController,
  });

  @override
  State<_OrganizationDetailsStep> createState() =>
      __OrganizationDetailsStepState();
}

class __OrganizationDetailsStepState extends State<_OrganizationDetailsStep> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Organization Details',
              style: TextStyle(
                color: AppColors.foreground,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'Organization Name',
              hint: 'Enter organization name',
              controller: widget.nameController,
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'Description (Optional)',
              hint: 'Enter description',
              controller: widget.descriptionController,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              hint: const Text(
                'Select a category',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
              decoration: InputDecoration(
                labelText: 'Category',
                labelStyle: const TextStyle(color: AppColors.foreground),
                filled: true,
                fillColor: AppColors.inputBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              dropdownColor: AppColors.inputBackground,
              style: const TextStyle(color: AppColors.foreground),
              items: widget.categories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue;
                  widget.onCategorySelected(newValue);
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a category';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'Public Contact Email',
              hint: 'Enter public contact email',
              controller: widget.emailController,
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'Public Contact Phone',
              hint: 'Enter public contact phone',
              controller: widget.phoneController,
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
      ),
    );
  }
}

// Step 3: Address Details
class _AddressDetailsStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController street1Controller;
  final TextEditingController street2Controller;
  final TextEditingController cityController;
  final TextEditingController stateController;
  final TextEditingController postalCodeController;
  final TextEditingController countryController;

  const _AddressDetailsStep({
    required this.formKey,
    required this.street1Controller,
    required this.street2Controller,
    required this.cityController,
    required this.stateController,
    required this.postalCodeController,
    required this.countryController,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Organization Address',
              style: TextStyle(
                color: AppColors.foreground,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'Street Line 1',
              hint: 'Enter street line 1',
              controller: street1Controller,
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'Street Line 2 (Optional)',
              hint: 'Enter street line 2',
              controller: street2Controller,
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'City',
              hint: 'Enter city',
              controller: cityController,
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'State',
              hint: 'Enter state',
              controller: stateController,
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'Postal Code',
              hint: 'Enter postal code',
              controller: postalCodeController,
            ),
            const SizedBox(height: 16),
            Costomtextfield(
              label: 'Country',
              hint: 'Enter country',
              controller: countryController,
            ),
          ],
        ),
      ),
    );
  }
}
