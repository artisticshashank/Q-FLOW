// ---------------- FILE: lib/features/user_dashboard/screens/user_dashboard.dart ----------------
// UPDATED: This file has been corrected for navigation stability and consistency.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:q_flow/core/common/error.dart';
import 'package:q_flow/core/common/loader.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/core/providers/role_provider.dart';
import 'package:q_flow/core/widgets/GlassmorphicContainer.dart';
import 'package:q_flow/features/User_auth/controller/user_auth_controller.dart';
import 'package:q_flow/features/user_dashboard/controller/user_dashboard_controller.dart';
import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/category_model.dart';
import 'package:q_flow/models/user_model.dart';
import 'package:q_flow/theme/app_theme.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:routemaster/routemaster.dart';

class UserdashBoard extends ConsumerWidget {
  const UserdashBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    if (user == null) {
      return const Scaffold(body: Loader());
    }

    return Scaffold(
      backgroundColor: AppTheme.darkTheme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          void _ = ref.refresh(dashboardStatsProvider(user.userId));
          void _ = ref.refresh(quickServicesProvider);
          void _ = ref.refresh(upcomingBookingsProvider(user.userId));
          void _ = ref.refresh(recentBookingsProvider(user.userId));
        },
        child: CustomScrollView(
          slivers: [
            _buildSliverHeader(user, context, ref),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatsCards(ref, user.userId, context),
                        const SizedBox(height: 24),
                        _buildQuickActions(context, ref),
                        const SizedBox(height: 24),
                        _buildUpcomingBookings(context, ref, user.userId),
                        const SizedBox(height: 24),
                        _buildRecentActivity(ref, user.userId, context),
                      ],
                    ),
                  ),
                ),
              ),
            ), // Closing SliverToBoxAdapter
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToSearch(context),
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.search, color: AppColors.accentForeground),
      ),
    );
  }

  SliverAppBar _buildSliverHeader(
    UserModel user,
    BuildContext context,
    WidgetRef ref,
  ) {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      expandedHeight: 220.0,
      pinned: true,
      elevation: 0,
      actions: [
        IconButton(
          onPressed: () =>
              ref.read(userAuthControllerProvider.notifier).logout(ref),
          icon: const Icon(Icons.logout, color: AppColors.accentForeground),
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all(AppColors.accent),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
        title: Row(
          children: [
            GestureDetector(
              onTap: () =>
                  ref.read(selectedRoleProvider.notifier).state = AppRole.none,
              child: const Icon(
                Icons.arrow_circle_left_outlined,
                size: 15,
                color: AppColors.background,
              ),
            ),
            SizedBox(height: 7),
            Text(
              'Welcome',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.background,
              ),
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/user_dashboard.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1300, maxHeight: 700),

              child: Padding(
                padding: const EdgeInsets.only(top: 50, left: 5, right: 5),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 15),
                        const Text(
                          "Effortless bookings for the servicesn you need without the wait",
                          style: TextStyle(
                            color: AppColors.background,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 4),
                        const Text(
                          'For All Your Bookings',
                          style: TextStyle(
                            color: AppColors.background,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => _navigateToSearch(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.foreground,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Book Now',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 20),
                              Icon(Icons.arrow_circle_right_outlined, size: 18),
                            ],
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
      ),
    );
  }

  Widget _buildStatsCards(WidgetRef ref, String userId, BuildContext context) {
    final statsAsync = ref.watch(dashboardStatsProvider(userId));
    return statsAsync.when(
      data: (stats) => Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          GestureDetector(
            onTap: () => Routemaster.of(context).push('/bookings'),
            child: _StatCard(
              icon: Icons.event_available,
              iconColor: AppColors.accent,
              value: stats.totalBookings.toString(),
              label: 'Total Bookings',
            ),
          ),
          _StatCard(
            icon: Icons.star,
            iconColor: Colors.amber,
            value: stats.averageRating.toStringAsFixed(1),
            label: 'Avg Rating',
          ),
          _StatCard(
            icon: Icons.access_time,
            iconColor: AppColors.success,
            value: stats.timeSaved,
            label: 'Time Saved',
          ),
        ],
      ),
      loading: () => const SizedBox(height: 90, child: Loader()),
      error: (err, stack) => ErrorText(error: err.toString()),
    );
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    final quickServicesAsync = ref.watch(quickServicesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Book',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 16),
        quickServicesAsync.when(
          data: (services) => LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 2;
              if (constraints.maxWidth > 800) {
                crossAxisCount = 4;
              } else if (constraints.maxWidth > 500) {
                crossAxisCount = 3;
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: services.length,
                itemBuilder: (context, index) =>
                    _QuickActionCard(category: services[index]),
              );
            },
          ),
          loading: () => const SizedBox(height: 150, child: Loader()),
          error: (err, stack) => ErrorText(error: err.toString()),
        ),
      ],
    );
  }

  Widget _buildUpcomingBookings(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) {
    final bookingsAsync = ref.watch(upcomingBookingsProvider(userId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Upcoming Bookings',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: AppColors.foreground),
            ),
            TextButton(
              onPressed: () => _showAllBookings(context),
              child: Text(
                'View All',
                style: TextStyle(color: AppColors.accent, fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        bookingsAsync.when(
          data: (bookings) {
            if (bookings.isEmpty) {
              return const Center(
                child: Text(
                  "No upcoming bookings.",
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bookings.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _UpcomingBookingCard(booking: bookings[index]),
            );
          },
          loading: () => const Loader(),
          error: (err, stack) => ErrorText(error: err.toString()),
        ),
      ],
    );
  }

  Widget _buildRecentActivity(
    WidgetRef ref,
    String userId,
    BuildContext context,
  ) {
    final bookingsAsync = ref.watch(recentBookingsProvider(userId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 16),
        bookingsAsync.when(
          data: (bookings) {
            if (bookings.isEmpty) {
              return const Center(
                child: Text(
                  "No recent activity.",
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bookings.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _RecentActivityCard(booking: bookings[index]),
            );
          },
          loading: () => const Loader(),
          error: (err, stack) => ErrorText(error: err.toString()),
        ),
      ],
    );
  }

  void _navigateToSearch(BuildContext context) {
    Routemaster.of(context).push('/search');
  }

  void _showAllBookings(BuildContext context) {
    Routemaster.of(context).push('/bookings');
  }
}

// --- UI Card Widgets ---

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(color: AppColors.mutedForeground, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final Category category;
  const _QuickActionCard({required this.category});

  IconData _getIconFromString(String iconName) {
    const icons = {
      'spa': Icons.spa,
      'restaurant': Icons.restaurant,
      'medical_services': Icons.medical_services,
      'fitness_center': Icons.fitness_center,
      'work': Icons.work,
      'shopping_bag': Icons.shopping_bag,
      'theaters': Icons.theaters,
      'school': Icons.school,
      'account_balance': Icons.account_balance,
      'storefront': Icons.storefront,
    };
    return icons[iconName.toLowerCase()] ?? Icons.storefront;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Routemaster.of(
        context,
      ).push('/search', queryParameters: {'category': category.name}),
      child: GlassmorphicContainer(
        borderRadius: 12,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                _getIconFromString(category.iconName),
                color: AppColors.accent,
                size: 28,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                  ),
                  Text(
                    category.subtitle,
                    style: TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${category.organizationCount} available',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingBookingCard extends StatelessWidget {
  final Booking booking;
  const _UpcomingBookingCard({required this.booking});

  void _showBookingDetails(BuildContext context, Booking booking) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Booking Details',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(color: AppColors.foreground),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: QrImageView(
                            data: booking.qrCodeData,
                            version: QrVersions.auto,
                            size: 180.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Show this QR code at ${booking.organizationName}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.mutedForeground),
                          textAlign: TextAlign.center,
                        ),
                        const Divider(height: 32),
                        _buildDetailRow('Service', booking.serviceName),
                        _buildDetailRow(
                          'Date',
                          DateFormat(
                            'MMMM d, yyyy',
                          ).format(booking.slotStartTime),
                        ),
                        _buildDetailRow(
                          'Time',
                          DateFormat('h:mm a').format(booking.slotStartTime),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Close',
                    style: TextStyle(color: AppColors.accent),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.mutedForeground)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showBookingDetails(context, booking),
      child: GlassmorphicContainer(
        borderRadius: 12,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      booking.organizationName,
                      style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: AppColors.accent,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${DateFormat('MMM d, yyyy').format(booking.slotStartTime)} at ${DateFormat('h:mm a').format(booking.slotStartTime)}',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      booking.status.name.toString(),
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Icon(Icons.qr_code, color: AppColors.accent, size: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  final Booking booking;
  const _RecentActivityCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    Color getStatusColor(BookingStatus status) {
      switch (status) {
        case BookingStatus.BookingCompleted:
          return AppColors.accent;
        case BookingStatus.BookingConfirmed:
          return AppColors.success;
        case BookingStatus.cancelled:
        case BookingStatus.noShow:
          return AppColors.destructive;
        case BookingStatus.checkedIn:
          return Colors.orange;
      }
    }

    IconData geticon(BookingStatus status) {
      switch (status) {
        case BookingStatus.BookingCompleted:
          return Icons.confirmation_num_rounded;
        case BookingStatus.BookingConfirmed:
          return Icons.check_circle;
        case BookingStatus.cancelled:
        case BookingStatus.noShow:
          return Icons.cancel_outlined;
        case BookingStatus.checkedIn:
          return Icons.indeterminate_check_box;
      }
    }

    return GlassmorphicContainer(
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                geticon(booking.status),
                color: getStatusColor(booking.status),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.serviceName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    booking.organizationName,
                    style: TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    DateFormat('MMM d, yyyy').format(booking.slotStartTime),
                    style: TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8), // Add some spacing
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: getStatusColor(booking.status).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        booking.status.name,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: getStatusColor(booking.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (booking.rating != null)
              Column(
                children: [
                  Row(
                    children: List.generate(5, (starIndex) {
                      return Icon(
                        starIndex < (booking.rating ?? 0)
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 16,
                      );
                    }),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.rating!.toStringAsFixed(1),
                    style: TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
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
