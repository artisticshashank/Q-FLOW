// ---------------- FILE: lib/features/add_services/screens/add_service_screen.dart ----------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/features/Orga_admin_dashboard/controller/orga_admin_dashboard_controller.dart';
import 'package:q_flow/features/add_services/controller/add_service_controller.dart';

import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/models/shedule_rule.dart';
import 'package:q_flow/theme/app_theme.dart';

import 'package:routemaster/routemaster.dart';
import 'package:uuid/uuid.dart';

class AddService extends ConsumerStatefulWidget {
  const AddService({super.key});

  @override
  ConsumerState<AddService> createState() => _AddServiceState();
}

class _AddServiceState extends ConsumerState<AddService> {
  final _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 6;

  // Form Controllers
  final _serviceNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _basePriceController = TextEditingController();
  final _durationController = TextEditingController();
  final _capacityController = TextEditingController();
  final _bufferTimeController = TextEditingController();
  final _cancellationPolicyController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _tagsController = TextEditingController();

  // State variables
  String? _selectedCategory;
  String _priceType = 'fixed';
  bool _isActive = true;
  int _advanceBookingHours = 24;
  bool _allowWaitlist = false;
  bool _requireDeposit = false;
  final List<String> _tags = [];

  // Schedule State
  final Map<int, bool> _workingDays = {
    1: false,
    2: false,
    3: false,
    4: false,
    5: false,
    6: false,
    7: false,
  }; // Mon-Sun
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);

  final List<String> _categories = [
    'Beauty & Wellness',
    'Food & Dining',
    'Healthcare',
    'Fitness & Sports',
    'Professional Services',
    'Retail & Shopping',
    'Entertainment',
    'Education',
    'Government',
    'Other',
  ];
  final List<String> _stepTitles = [
    'Basic Info',
    'Pricing',
    'Capacity',
    'Schedule',
    'Policies',
    'Media',
  ];

  ServiceModel? serviceToEdit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      serviceToEdit = ref.read(serviceToEditProvider);
      if (serviceToEdit != null) {
        _populateFieldsForEdit(serviceToEdit!);
      }
    });

    _serviceNameController.addListener(() => setState(() {}));
    _descriptionController.addListener(() => setState(() {}));
    _basePriceController.addListener(() => setState(() {}));
    _durationController.addListener(() => setState(() {}));
    _capacityController.addListener(() => setState(() {}));
    _bufferTimeController.addListener(() => setState(() {}));
    _cancellationPolicyController.addListener(() => setState(() {}));
  }

  void _populateFieldsForEdit(ServiceModel service) {
    setState(() {
      _serviceNameController.text = service.name;
      _descriptionController.text = service.description;
      _selectedCategory = service.category;
      _basePriceController.text = service.price.toString();
      _durationController.text = service.duration.toString();
      _priceType = service.priceType;
      _capacityController.text = service.capacity.toString();
      _bufferTimeController.text = service.bufferTime.toString();
      _isActive = service.isActive;
      _imageUrlController.text = service.imageUrl;
      _cancellationPolicyController.text = service.cancellationPolicy;
      _advanceBookingHours = service.advanceBookingHours;
      _allowWaitlist = service.allowWaitlist;
      _requireDeposit = service.requireDeposit;
      _tags.addAll(service.tags);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _serviceNameController.dispose();
    _descriptionController.dispose();
    _basePriceController.dispose();
    _durationController.dispose();
    _capacityController.dispose();
    _bufferTimeController.dispose();
    _cancellationPolicyController.dispose();
    _imageUrlController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_canProceed()) {
      if (_currentStep < _totalSteps - 1) {
        setState(() => _currentStep++);
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        _submitService();
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _submitService() {
    final organization = ref.read(organizationProvider);
    if (organization == null) return;

    final List<ScheduleRule> scheduleRules = [];
    _workingDays.forEach((day, isActive) {
      if (isActive) {
        scheduleRules.add(
          ScheduleRule(
            ruleId: const Uuid().v4(),
            serviceId: '',
            organizationId: organization.organizationId,
            dayOfWeek: day,
            openingTime: _startTime,
            closingTime: _endTime,
          ),
        );
      }
    });

    if (serviceToEdit != null) {
      ref
          .read(addServiceProvider.notifier)
          .editService(
            context: context,
            existingService: serviceToEdit!,
            name: _serviceNameController.text.trim(),
            description: _descriptionController.text.trim(),
            category: _selectedCategory ?? 'Other',
            price: double.tryParse(_basePriceController.text.trim()) ?? 0.0,
            duration: int.tryParse(_durationController.text.trim()) ?? 0,
            priceType: _priceType,
            capacity: int.tryParse(_capacityController.text.trim()) ?? 1,
            bufferTime: int.tryParse(_bufferTimeController.text.trim()) ?? 0,
            isActive: _isActive,
            imageUrl: _imageUrlController.text.trim(),
            cancellationPolicy: _cancellationPolicyController.text.trim(),
            advanceBookingHours: _advanceBookingHours,
            allowWaitlist: _allowWaitlist,
            requireDeposit: _requireDeposit,
            tags: _tags,
            scheduleRules: scheduleRules,
            onSuccess: () => _showSuccessDialog(isEditing: true),
          );
    } else {
      ref
          .read(addServiceProvider.notifier)
          .addService(
            context: context,
            name: _serviceNameController.text.trim(),
            description: _descriptionController.text.trim(),
            category: _selectedCategory ?? 'Other',
            price: double.tryParse(_basePriceController.text.trim()) ?? 0.0,
            duration: int.tryParse(_durationController.text.trim()) ?? 0,
            priceType: _priceType,
            capacity: int.tryParse(_capacityController.text.trim()) ?? 1,
            bufferTime: int.tryParse(_bufferTimeController.text.trim()) ?? 0,
            isActive: _isActive,
            imageUrl: _imageUrlController.text.trim(),
            cancellationPolicy: _cancellationPolicyController.text.trim(),
            advanceBookingHours: _advanceBookingHours,
            allowWaitlist: _allowWaitlist,
            requireDeposit: _requireDeposit,
            tags: _tags,
            scheduleRules: scheduleRules,
            onSuccess: () => _showSuccessDialog(),
          );
    }
  }

  void _showSuccessDialog({bool isEditing = false}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: AppColors.success,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                isEditing ? 'Service Updated!' : 'Service Added!',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: AppColors.foreground),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                '"${_serviceNameController.text}" has been ${isEditing ? 'updated' : 'added'}.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Routemaster.of(context).pop();
                  },
                  child: const Text('Back to Dashboard'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _serviceNameController.text.isNotEmpty &&
            _descriptionController.text.isNotEmpty &&
            _selectedCategory != null;
      case 1:
        return _basePriceController.text.isNotEmpty &&
            _durationController.text.isNotEmpty;
      case 2:
        return _capacityController.text.isNotEmpty &&
            _bufferTimeController.text.isNotEmpty;
      case 3:
        return _workingDays.containsValue(true);
      case 4:
        return _cancellationPolicyController.text.isNotEmpty;
      case 5:
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(addServiceProvider);
    final isEditing = serviceToEdit != null;
    final canProceed = _canProceed();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                _buildHeader(context, isEditing),
                _buildProgressBar(),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildBasicInfoStep(),
                      _buildPricingStep(),
                      _buildCapacityStep(),
                      _buildScheduleStep(),
                      _buildPoliciesStep(),
                      _buildMediaStep(),
                    ],
                  ),
                ),
                _buildNavigationButtons(isLoading, isEditing, canProceed),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isEditing) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Routemaster.of(context).pop(),
            child: const CircleAvatar(
              backgroundColor: AppColors.card,
              child: Icon(
                Icons.arrow_back,
                color: AppColors.foreground,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  isEditing ? 'Edit Service' : 'Add New Service',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.foreground,
                  ),
                ),
                Text(
                  'Step ${_currentStep + 1} of $_totalSteps: ${_stepTitles[_currentStep]}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 56),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: List.generate(_totalSteps, (index) {
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < _totalSteps - 1 ? 4 : 0),
              decoration: BoxDecoration(
                color: index <= _currentStep
                    ? AppColors.accent
                    : AppColors.muted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNavigationButtons(
    bool isLoading,
    bool isEditing,
    bool canProceed,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                child: const Text(
                  'Previous',
                  style: TextStyle(color: AppColors.foreground),
                ),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: (isLoading || !canProceed) ? null : _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: (isLoading || !canProceed)
                    ? AppColors.muted
                    : AppColors.accent,
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      _currentStep == _totalSteps - 1
                          ? (isEditing ? 'Update Service' : 'Create Service')
                          : 'Next',
                      style: TextStyle(color: AppColors.accentForeground),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContainer({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.foreground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return _buildStepContainer(
      title: 'Service Details',
      icon: Icons.add_circle_outline,
      children: [
        Text(
          'Service Name *',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        TextField(
          style: TextStyle(color: AppColors.foreground),
          controller: _serviceNameController,
          decoration: const InputDecoration(
            hintText: 'e.g., Haircut, Consultation',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Category *',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedCategory,
          decoration: const InputDecoration(
            hintText: 'Select a category',
            hintStyle: TextStyle(color: AppColors.foreground),
          ),
          dropdownColor: AppColors.card,
          items: _categories
              .map(
                (c) => DropdownMenuItem(
                  value: c,
                  child: Text(c, style: TextStyle(color: AppColors.foreground)),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedCategory = value),
        ),
        const SizedBox(height: 20),
        Text(
          'Description *',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        TextField(
          style: TextStyle(color: AppColors.foreground),
          controller: _descriptionController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Describe what this service includes...',
          ),
        ),
      ],
    );
  }

  Widget _buildPricingStep() {
    return _buildStepContainer(
      title: 'Pricing & Duration',
      icon: Icons.attach_money,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Base Price ₹',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    style: TextStyle(color: AppColors.foreground),
                    controller: _basePriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: ' ₹ 25'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Duration (minutes) *',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    style: TextStyle(color: AppColors.foreground),
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: '30'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Pricing Type',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            _buildPriceTypeButton('Fixed Price', 'fixed'),
            _buildPriceTypeButton('Per Hour', 'hourly'),
            _buildPriceTypeButton('Custom', 'custom'),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceTypeButton(String label, String value) {
    final isSelected = _priceType == value;
    return GestureDetector(
      onTap: () => setState(() => _priceType = value),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : AppColors.inputBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.foreground,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCapacityStep() {
    return _buildStepContainer(
      title: 'Capacity Settings',
      icon: Icons.people_outline,
      children: [
        Text(
          'Maximum Capacity per Slot *',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        TextField(
          style: TextStyle(color: AppColors.foreground),
          controller: _capacityController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: '3',
            helperText: 'How many customers can be served simultaneously?',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Buffer Time (minutes) *',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        TextField(
          style: TextStyle(color: AppColors.foreground),
          controller: _bufferTimeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: '5',
            helperText: 'Time between appointments for cleaning/setup',
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Active',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.foreground,
                      ),
                    ),
                    Text(
                      'Customers can book this service',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
                activeThumbColor: AppColors.accent,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleStep() {
    return _buildStepContainer(
      title: 'Working Schedule',
      icon: Icons.calendar_today_outlined,
      children: [
        Text(
          'Working Days *',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        for (var day in _workingDays.entries)
          SwitchListTile(
            title: Text(
              [
                '',
                'Monday',
                'Tuesday',
                'Wednesday',
                'Thursday',
                'Friday',
                'Saturday',
                'Sunday',
              ][day.key],
              style: TextStyle(color: AppColors.foreground),
            ),
            value: day.value,
            onChanged: (bool value) =>
                setState(() => _workingDays[day.key] = value),
          ),
        const SizedBox(height: 16),
        Text(
          'Working Hours',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _startTime,
                  );
                  if (time != null) setState(() => _startTime = time);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Start Time',
                    labelStyle: TextStyle(color: AppColors.accent),
                    suffixIcon: Icon(
                      Icons.access_time,
                      color: AppColors.accentForeground,
                    ),
                  ),
                  child: Text(
                    _startTime.format(context),
                    style: TextStyle(color: AppColors.foreground),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _endTime,
                  );
                  if (time != null) setState(() => _endTime = time);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'End Time',
                    labelStyle: TextStyle(color: AppColors.accent),
                    suffixIcon: Icon(
                      Icons.access_time,
                      color: AppColors.accentForeground,
                    ),
                  ),
                  child: Text(
                    _endTime.format(context),
                    style: TextStyle(color: AppColors.foreground),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPoliciesStep() {
    return _buildStepContainer(
      title: 'Booking Policies',
      icon: Icons.info_outline,
      children: [
        Text(
          'Cancellation Policy *',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        TextField(
          style: TextStyle(color: AppColors.foreground),
          controller: _cancellationPolicyController,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText:
                'e.g., Cancellations must be made at least 2 hours in advance...',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Advance Booking (hours) *',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          initialValue: _advanceBookingHours,
          items: [1, 2, 4, 8, 12, 24, 48, 72]
              .map(
                (h) => DropdownMenuItem(
                  value: h,
                  child: Text('$h hours in advance'),
                ),
              )
              .toList(),
          onChanged: (value) =>
              setState(() => _advanceBookingHours = value ?? 24),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: Text(
            'Allow Waitlist',
            style: TextStyle(color: AppColors.foreground),
          ),
          subtitle: Text(
            'Let customers join a waitlist when slots are full',
            style: TextStyle(color: AppColors.mutedForeground),
          ),
          value: _allowWaitlist,
          onChanged: (value) => setState(() => _allowWaitlist = value),
        ),
        SwitchListTile(
          title: Text(
            'Require Deposit',
            style: TextStyle(color: AppColors.foreground),
          ),
          subtitle: Text(
            'Require payment upfront to confirm booking',
            style: TextStyle(color: AppColors.mutedForeground),
          ),
          value: _requireDeposit,
          onChanged: (value) => setState(() => _requireDeposit = value),
        ),
      ],
    );
  }

  Widget _buildMediaStep() {
    return _buildStepContainer(
      title: 'Photos & Media',
      icon: Icons.photo_camera_back_outlined,
      children: [
        Text(
          'Service Photo (Optional)',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        Container(
          height: 150,
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Icon(
              Icons.camera_alt,
              size: 40,
              color: AppColors.mutedForeground,
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          style: TextStyle(color: AppColors.foreground),
          controller: _imageUrlController,
          decoration: const InputDecoration(hintText: 'Or paste image URL'),
        ),
        const SizedBox(height: 24),
        Text(
          'Service Tags (Optional)',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 8),
        TextField(
          style: TextStyle(color: AppColors.foreground),
          controller: _tagsController,
          decoration: InputDecoration(
            hintText: 'e.g., Quick, Professional, Premium',
            suffixIcon: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                if (_tagsController.text.isNotEmpty) {
                  setState(() {
                    _tags.add(_tagsController.text.trim());
                    _tagsController.clear();
                  });
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: _tags
              .map(
                (tag) => Chip(
                  label: Text(tag),
                  onDeleted: () => setState(() => _tags.remove(tag)),
                  backgroundColor: AppColors.muted,
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}