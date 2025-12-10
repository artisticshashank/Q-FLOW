import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:q_flow/core/common/loader.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/core/widgets/GlassmorphicContainer.dart';
import 'package:q_flow/features/User_auth/controller/user_auth_controller.dart';
import 'package:q_flow/features/user_dashboard/controller/user_dashboard_controller.dart';
import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/theme/app_theme.dart';

class AllBookingsScreen extends ConsumerStatefulWidget {
  const AllBookingsScreen({super.key});

  @override
  ConsumerState<AllBookingsScreen> createState() => _AllBookingsScreenState();
}

class _AllBookingsScreenState extends ConsumerState<AllBookingsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    if (user == null) {
      return const Scaffold(body: Loader());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_circle_left_outlined,
            color: AppColors.foreground,
          ),
        ),
        backgroundColor: AppColors.background,
        title: const Text(
          'My Bookings',
          style: TextStyle(color: AppColors.foreground),
        ),
        bottom: TabBar(
          indicatorColor: AppColors.accent,
          unselectedLabelColor: AppColors.accentForeground,
          labelColor: AppColors.accentForeground,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          controller: _tabController,
          tabs: const [
            Tab(text: 'Upcoming & Completed_Bookingd'),
            Tab(text: 'CheckedIn'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBookingList(
            allUpcomingBookingsProvider(user.userId),
            isUpcoming: true,
          ),
          _buildBookingList(
            allCompletedBookingsProvider(user.userId),
            isCompleted: true,
          ),
          _buildBookingList(allCancelledBookingsProvider(user.userId)),
        ],
      ),
    );
  }

  Widget _buildBookingList(
    StreamProvider<List<Booking>> provider,
    {
    bool isCompleted = false,
    bool isUpcoming = false,
  }) {
    return ref.watch(provider).when(
          data: (bookings) {
            if (bookings.isEmpty) {
              return const Center(
                child: Text(
                  "No bookings in this category.",
                  style: TextStyle(color: AppColors.mutedForeground),
                ),
              );
            }
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    return _BookingListItem(
                      booking: bookings[index],
                      isCompleted: isCompleted,
                      isUpcoming: isUpcoming,
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12), // Add space between items
                ),
              ),
            );
          },
          loading: () => const Loader(),
          error: (e, s) => Center(child: Text(e.toString())),
        );
  }
}

class _BookingListItem extends StatelessWidget {
  final Booking booking;
  final bool isCompleted;
  final bool isUpcoming;
  const _BookingListItem({
    required this.booking,
    this.isCompleted = false,
    this.isUpcoming = false,
  });

  void _showRatingDialog(BuildContext context, WidgetRef ref, Booking booking) {
    double currentRating = booking.rating ?? 3.0;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppColors.card,
              title: const Text(
                'Rate Your Experience',
                style: TextStyle(color: AppColors.foreground),
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'How was your experience with ${booking.serviceName}?',
                      style: const TextStyle(color: AppColors.foreground),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < currentRating
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.amber,
                          ),
                          onPressed: () {
                            setState(() {
                              currentRating = index + 1.0;
                            });
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.accent),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    // Assuming AppColors.accent is defined
                    backgroundColor: AppColors.border,
                  ),
                  onPressed: () {
                    // Ensure the controller is correctly initialized and available
                    // This part of the code assumes userDashboardControllerProvider is correctly set up
                    // and provides an instance of UserDashboardController.
                    ref
                        .read(userDashboardControllerProvider)
                        .rateBooking(
                          booking.bookingId,
                          currentRating,
                          context,
                        );
                    Navigator.of(context).pop();
                    // Optionally, refresh the list of bookings to show the new rating
                    // ref.invalidate(allCompletedBookingsProvider(booking.userId));
                  },
                  child: const Text(
                    'Submit',
                    style: TextStyle(color: AppColors.accentForeground),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showCancelConfirmationDialog(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card, // Assuming AppColors.card is defined
          title: const Text(
            'Cancel Booking',
            style: TextStyle(color: AppColors.foreground),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Text(
              'Are you sure you want to cancel your booking for "${booking.serviceName}"?',
              style: const TextStyle(color: AppColors.foreground),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'No',
                style: TextStyle(color: AppColors.accent),
              ),
            ),
            TextButton(
              onPressed: () {
                // This part of the code assumes userDashboardControllerProvider is correctly set up
                ref
                    .read(userDashboardControllerProvider)
                    .cancelBooking(booking.bookingId, context);
                Navigator.of(context).pop();
              },
              child: const Text(
                'Yes, Cancel',
                style: TextStyle(color: AppColors.destructive),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      borderRadius: 16,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.serviceName, // Assuming booking.serviceName is a String
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: AppColors.foreground),
            ),
            Text(
              booking.organizationName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.mutedForeground,
                // Assuming AppColors.mutedForeground is defined
              ),
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat(
                'MMMM d, yyyy \'at\' h:mm a',
              ).format(booking.slotStartTime),
              style: const TextStyle(color: AppColors.foreground),
            ),
            const Divider(height: 24),
            Row(
              children: [
                if (isCompleted && booking.rating == null)
                  Consumer(
                    builder: (context, ref, child) {
                      return ElevatedButton.icon(
                        onPressed: () =>
                            _showRatingDialog(context, ref, booking),
                        icon: const Icon(
                          Icons.star_outline,
                          size: 16,
                          color: Colors.amber,
                        ),
                        label: const Text(
                          'Rate Now',
                          style: TextStyle(color: Colors.amber),
                        ),
                        style: ElevatedButton.styleFrom(
                          // Assuming AppColors.accent is defined
                          backgroundColor: AppColors.border,
                        ),
                      );
                    },
                  ),
                if (isCompleted && booking.rating != null)
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'You rated: ${booking.rating!.toStringAsFixed(1)}',
                        style: const TextStyle(color: AppColors.foreground),
                      ),
                    ],
                  ),
                if (isUpcoming)
                  Consumer(
                    builder: (context, ref, child) {
                      return OutlinedButton(
                        onPressed: () => _showCancelConfirmationDialog(
                          context,
                          ref,
                          booking,
                        ),
                        style: OutlinedButton.styleFrom(
                          // Assuming AppColors.destructive is defined
                          foregroundColor: AppColors.destructive,
                        ),
                        child: const Text('Cancel Booking'),
                      );
                    },
                  ),
                const Spacer(),
                if (booking.status.name == BookingStatus.BookingCompleted.name)
                  Text(
                    booking.status.name.toUpperCase(),
                    style: TextStyle(
                      // Assuming AppColors.success is defined
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (booking.status.name == BookingStatus.cancelled.name)
                  Text(
                    booking.status.name.toUpperCase(),
                    style: TextStyle(
                      // Assuming AppColors.success is defined
                      color: AppColors.destructive,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                if (booking.status.name == BookingStatus.checkedIn.name)
                  Text(
                    booking.status.name.toUpperCase(),
                    style: TextStyle(
                      // Assuming AppColors.success is defined
                      color: AppColors.destructiveForeground,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}