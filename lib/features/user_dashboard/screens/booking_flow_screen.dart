import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:q_flow/core/common/loader.dart';
import 'package:q_flow/core/widgets/GlassmorphicContainer.dart';
import 'package:q_flow/features/User_auth/controller/user_auth_controller.dart';
import 'package:q_flow/features/user_dashboard/controller/booking_flow_controller.dart';
import 'package:q_flow/features/user_dashboard/controller/service_search_controller.dart';
import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/models/timeslot_model.dart';
import 'package:q_flow/theme/app_theme.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:routemaster/routemaster.dart';

class BookingFlowScreen extends ConsumerStatefulWidget {
  final ServiceModel service;
  final String OrganizationId;

  const BookingFlowScreen({
    super.key,
    required this.service,
    required this.OrganizationId,
  });

  @override
  ConsumerState<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends ConsumerState<BookingFlowScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _notesController = TextEditingController();

  int _currentStep = 0;
  DateTime? _selectedDate;
  TimeSlot? _selectedSlot;
  Booking? _completedBooking;

  final List<String> _stepTitles = [
    'Select Date',
    'Choose Time',
    'Confirm Details',
    'Booking Complete',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _stepTitles.length - 1) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _createBooking(String organizationName) async {
    final user = ref.watch(userProvider);
    if (_selectedSlot == null) return;

    final booking = await ref
        .read(bookingFlowControllerProvider.notifier)
        .createBooking(
          organizationName: organizationName,
          context: context,
          service: widget.service,
          slot: _selectedSlot!,
          notes: _notesController.text.trim(),
          userId: user!.userId, // Placeholder
          userName: user.firstName, // Placeholder
        );

    if (booking != null) {
      setState(() => _completedBooking = booking);
      _nextStep();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Add the "return" keyword here
    return ref
        .watch(getOrganizationByIdProvider(widget.OrganizationId))
        .when(
          data: (organization) {
            // This Scaffold is now correctly returned when data is available
            return Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      children: [
                        _buildHeader(organization.name), // Pass the fetched data
                        _buildProgressIndicator(),
                        Expanded(
                          child: PageView(
                            controller: _pageController,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              _buildDateSelection(),
                              _buildTimeSelection(),
                              _buildConfirmation(organization.name),
                              _buildCompletion(),
                            ],
                          ),
                        ),
                        // Assuming you have navigation buttons, they should be here
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
          // It's good practice to wrap these in a Scaffold too
          loading: () => const Scaffold(body: Loader()),
          error: (e, s) => Scaffold(body: Center(child: Text(e.toString()))),
        );
  }

  Widget _buildHeader(String Organizationname) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: _currentStep == 0
                ? () => Navigator.of(context).pop()
                : _prevStep,
            icon: Icon(
              Icons.arrow_circle_left_outlined,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.service.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.accentForeground,
                  ),
                ),
                Text(
                  Organizationname,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.accentForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          Row(
            children: List.generate(_stepTitles.length, (index) {
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(
                    right: index < _stepTitles.length - 1 ? 8 : 0,
                  ),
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
          const SizedBox(height: 12),
          Text(
            'Step ${_currentStep + 1} :  ${_stepTitles[_currentStep]}',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium!.copyWith(color: AppColors.accentForeground),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelection() {
    final now = DateTime.now();
    final dates = List.generate(14, (index) => now.add(Duration(days: index)));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 2;
              if (constraints.maxWidth > 500) {
                crossAxisCount = 4;
              } else if (constraints.maxWidth > 300) {
                crossAxisCount = 3;
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                itemCount: dates.length,
                itemBuilder: (context, index) {
                  final date = dates[index];
                  final isSelected =
                      _selectedDate != null &&
                      DateUtils.isSameDay(date, _selectedDate);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = date),
                    child: GlassmorphicContainer(
                      borderRadius: 12,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accent
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('MMM d').format(date),
                              style: TextStyle(
                                color: isSelected ? AppColors.accent : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              DateFormat('EEEE').format(date),
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.accent
                                    : Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.accentForeground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _selectedDate != null ? _nextStep : null,
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSelection() {
    if (_selectedDate == null) {
      return const Center(child: Text('Please select a date first'));
    }

    final slotsAsync = ref.watch(
      availableSlotsProvider((service: widget.service, date: _selectedDate!)),
    );

    return slotsAsync.when(
      data: (slots) {
        if (slots.isEmpty) {
          return const Center(child: Text("No available slots for this date."));
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = 2;
                  if (constraints.maxWidth > 500) {
                    crossAxisCount = 4;
                  } else if (constraints.maxWidth > 300) {
                    crossAxisCount = 3;
                  }
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.5,
                    ),
                    itemCount: slots.length,
                    itemBuilder: (context, index) {
                      final slot = slots[index];
                      final isSelected = _selectedSlot?.startTime == slot.startTime;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedSlot = slot),
                        child: GlassmorphicContainer(
                          borderRadius: 12,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accent
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('h:mm a').format(slot.startTime),
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppColors.accent
                                        : Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${slot.availableSpots} spots left',
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppColors.accent
                                        : Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.accentForeground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _selectedSlot != null ? _nextStep : null,
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Loader(),
      error: (e, s) => Center(child: Text(e.toString())),
    );
  }

  Widget _buildConfirmation(String Organizationname) {
    final isLoading = ref.watch(bookingFlowControllerProvider);

    // FIX: Add a null check here. If the data isn't ready, show a loader.
    if (_selectedDate == null || _selectedSlot == null) {
      return const Loader();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          GlassmorphicContainer(
            borderRadius: 12,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _buildDetailRow('Service', widget.service.name),
                  _buildDetailRow(
                    'Date',
                    DateFormat('MMMM d, yyyy').format(_selectedDate!),
                  ),
                  _buildDetailRow(
                    'Time',
                    DateFormat('h:mm a').format(_selectedSlot!.startTime),
                  ),
                  _buildDetailRow(
                    'Price',
                    '\$${widget.service.price.toStringAsFixed(2)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Additional Notes (Optional)',
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.accentForeground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: isLoading
                  ? null
                  : () => _createBooking(Organizationname),
              child: isLoading ? const Loader() : const Text('Confirm Booking'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.mutedForeground)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletion() {
    if (_completedBooking == null) {
      return const Center(child: Text("Something went wrong."));
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 80),
          const SizedBox(height: 24),
          const Text(
            'Booking Confirmed!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Your booking for ${widget.service.name} is confirmed.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 32),
          GlassmorphicContainer(
            borderRadius: 16,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Text(
                    'Show this QR at check-in',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: QrImageView(
                      data: _completedBooking!.qrCodeData,
                      version: QrVersions.auto,
                      size: 200.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.accentForeground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Routemaster.of(context).pop(),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}