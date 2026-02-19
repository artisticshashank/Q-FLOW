import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:q_flow/core/common/loader.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/core/providers/role_provider.dart';
import 'package:q_flow/features/Orga_adminAuth/controller/Orga_adminAuth_controller.dart';
import 'package:q_flow/theme/app_theme.dart';
import 'package:routemaster/routemaster.dart';
import 'package:q_flow/features/Orga_admin_dashboard/controller/orga_admin_dashboard_controller.dart';
import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/core/widgets/GlassmorphicContainer.dart';

class OrganizationDashboard extends ConsumerStatefulWidget {
  const OrganizationDashboard({super.key});

  @override
  ConsumerState<OrganizationDashboard> createState() =>
      _OrganizationDashboardState();
}

class _OrganizationDashboardState extends ConsumerState<OrganizationDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orgaAdminDashboardControllerProvider.notifier).getOrganization();
    });
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final organization = ref.watch(organizationProvider);
    final isLoading = ref.watch(orgaAdminDashboardControllerProvider);

    if (isLoading && organization == null) {
      return const Scaffold(body: Loader());
    }
    if (organization == null && isLoading) {
      return const Scaffold(body: Loader());
    }

    if (organization == null) {
      Future.delayed(const Duration(seconds: 10), () {
        if (organization == null) {
          setState(() {}); // Trigger rebuild to show error message
        }
      });

      return const Scaffold(
        body: Center(child: Text("Could not load organization.")),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, organization.name),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(context, organization.organizationId),
                  _buildBookingsTab(context, organization.organizationId),
                  _buildServicesTab(context, organization.organizationId),
                  _buildAnalyticsTab(context, organization.organizationId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String organizationName) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GlassmorphicContainer(
            onTap: () {
              ref.read(selectedRoleProvider.notifier).state = AppRole.none;
            },
            borderRadius: 12,
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(
                Icons.arrow_back,
                color: AppColors.foreground,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              organizationName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.accentForeground,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GlassmorphicContainer(
            onTap: () =>
                ref.read(orgaAdminAuthControllerProvider.notifier).logout(ref),
            borderRadius: 12,
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(
                Icons.logout_outlined,
                color: AppColors.foreground,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.card.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: AppColors.accentForeground,
        unselectedLabelColor: AppColors.mutedForeground,
        labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.accentForeground,
        ),
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Bookings'),
          Tab(text: 'Services'),
          Tab(text: 'Analytics'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context, String organizationId) {
    final todayStatsAsync = ref.watch(getTodayStatsProvider(organizationId));
    final upcomingBookingsAsync = ref.watch(
      getUpcomingBookingsProvider(organizationId),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              todayStatsAsync.when(
                data: (stats) => LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 2;
                    if (constraints.maxWidth > 600) {
                      crossAxisCount = 4;
                    }
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.6,
                      children: [
                        _buildStatCard(
                          'Today\'s Bookings',
                          stats.totalBookings.toString(),
                          Icons.calendar_today,
                          AppColors.accent,
                        ),
                        _buildStatCard(
                          'Checked In',
                          stats.checkedIn.toString(),
                          Icons.check_circle,
                          AppColors.success,
                        ),
                        _buildStatCard(
                          'Revenue',
                          'Γé╣${stats.revenue.toStringAsFixed(0)}',
                          Icons.attach_money,
                          AppColors.accent,
                        ),
                        _buildStatCard(
                          'Waitlist',
                          stats.waitlist.toString(),
                          Icons.schedule,
                          Colors.orange,
                        ),
                      ],
                    );
                  },
                ),
                loading: () => const SizedBox(height: 200, child: Loader()),
                error: (e, s) => Center(
                  child: Text(
                    e.toString(),
                    style: TextStyle(color: AppColors.destructiveForeground),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildQuickActions(context),
              const SizedBox(height: 24),
              upcomingBookingsAsync.when(
                data: (bookings) => _buildNextBookings(context, bookings),
                loading: () => const SizedBox(height: 150, child: Loader()),
                error: (e, s) => Center(
                  child: Text(
                    e.toString(),
                    style: TextStyle(color: AppColors.destructiveForeground),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServicesTab(BuildContext context, String organizationId) {
    final servicesAsync = ref.watch(getServicesProvider(organizationId));
    return servicesAsync.when(
      data: (services) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Manage Services',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.foreground,
                      ),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                      ),
                      onPressed: () {
                        ref.read(serviceToEditProvider.notifier).state = null;
                        Routemaster.of(context).push('/add-service');
                      },
                      icon: const Icon(
                        Icons.add_business_outlined,
                        size: 16,
                        color: AppColors.foreground,
                      ),
                      label: const Text(
                        'Add Service',
                        style: TextStyle(color: AppColors.foreground),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (services.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 40.0),
                    child: Center(
                      child: Text(
                        "No services created yet.",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _buildServiceCard(context, services[index]),
                  ),
              ],
            ),
          ),
        ),
      ),
      loading: () => const Loader(),
      error: (e, s) => Center(
        child: Text(
          e.toString(),
          style: TextStyle(color: AppColors.destructiveForeground),
        ),
      ),
    );
  }

  Widget _buildBookingsTab(BuildContext context, String organizationId) {
    final todaysBookingsAsync = ref.watch(
      getTodaysBookingsProvider(organizationId),
    );
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Bookings",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.foreground,
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                    ),
                    onPressed: () {},
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      size: 16,
                      color: AppColors.foreground,
                    ),
                    label: const Text(
                      'Add Booking',
                      style: TextStyle(color: AppColors.foreground),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: todaysBookingsAsync.when(
                  data: (bookings) {
                    if (bookings.isEmpty) {
                      return Center(
                        child: Text(
                          "No bookings for today.",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.mutedForeground),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: bookings.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _BookingCard(booking: bookings[index]);
                      },
                    );
                  },
                  loading: () => const Loader(),
                  error: (e, s) => Center(
                    child: Text(
                      e.toString(),
                      style: TextStyle(color: AppColors.destructiveForeground),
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

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return GlassmorphicContainer(
      borderRadius: 12,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
                Icon(icon, color: iconColor, size: 20),
              ],
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppColors.foreground,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return GlassmorphicContainer(
      borderRadius: 12,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.foreground),
          ),
          const SizedBox(height: 16),
          _buildActionButton('Scan Customer QR', Icons.qr_code_scanner, () {
            Routemaster.of(context).push('/qr-scanner');
          }),
          const SizedBox(height: 12),
          _buildActionButton('Add Walk-in Customer', Icons.person_add, () {}),
        ],
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accent, size: 18),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.foreground),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextBookings(
    BuildContext context,
    List<Booking> upcomingBookings,
  ) {
    return GlassmorphicContainer(
      borderRadius: 12,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Next Bookings',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.foreground),
          ),
          const SizedBox(height: 16),
          if (upcomingBookings.isEmpty)
            Center(
              child: Text(
                "No upcoming bookings.",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedForeground,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: upcomingBookings.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 24, color: AppColors.border),
              itemBuilder: (context, index) {
                final booking = upcomingBookings[index];
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.userName,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.foreground,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            booking.serviceName,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.mutedForeground),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      DateFormat('h:mm a').format(booking.slotStartTime),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, ServiceModel service) {
    return GlassmorphicContainer(
      borderRadius: 12,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: AppColors.accent.withOpacity(0.2),
            ),
            child: const Icon(
              Icons.design_services,
              color: AppColors.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.foreground,
                  ),
                ),
                Text(
                  '${service.duration}min ΓÇó \$${service.price.toStringAsFixed(0)} ΓÇó Capacity: ${service.capacity}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: service.isActive
                  ? AppColors.success.withOpacity(0.2)
                  : AppColors.muted.withOpacity(0.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              service.isActive ? 'Active' : 'Inactive',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: service.isActive
                    ? AppColors.success
                    : AppColors.mutedForeground,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                ref.read(serviceToEditProvider.notifier).state = service;
                Routemaster.of(context).push('/add-service');
              } else if (value == 'toggle') {
                ref
                    .read(orgaAdminDashboardControllerProvider.notifier)
                    .updateServiceStatus(service.id, !service.isActive);
              } else if (value == 'delete') {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Delete Service'),
                      content: Text(
                        'Are you sure you want to delete "${service.name}"? This action cannot be undone.',
                      ),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Cancel'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        TextButton(
                          child: const Text(
                            'Delete',
                            style: TextStyle(color: AppColors.destructive),
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            ref
                                .read(
                                  orgaAdminDashboardControllerProvider.notifier,
                                )
                                .deleteService(service.id, context);
                          },
                        ),
                      ],
                    );
                  },
                );
              }
            },
            icon: const Icon(
              Icons.more_vert,
              size: 16,
              color: AppColors.mutedForeground,
            ),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'edit',
                child: Text('Edit Service'),
              ),
              PopupMenuItem<String>(
                value: 'toggle',
                child: Text(
                  service.isActive ? 'Set as Inactive' : 'Set as Active',
                ),
              ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Text(
                  'Delete Service',
                  style: TextStyle(color: AppColors.destructive),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab(BuildContext context, String organizationId) {
    final analyticsAsync = ref.watch(getAnalyticsProvider(organizationId));
    return analyticsAsync.when(
      data: (analytics) => RefreshIndicator(
        onRefresh: () async {
          void _ = ref.refresh(getAnalyticsProvider(organizationId));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Rating',
                          analytics.averageRating.toStringAsFixed(1),
                          Icons.star,
                          Colors.amber,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'Repeat Customers',
                          '${analytics.repeatCustomerPercentage}%',
                          Icons.people,
                          AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildWeeklyTrend(context, analytics.weeklyBookingCounts),
                  const SizedBox(height: 24),
                  _buildPopularSlots(context, analytics.popularTimeSlots),
                ],
              ),
            ),
          ),
        ),
      ),
      loading: () => const Loader(),
      error: (e, s) => Center(
        child: Text(
          e.toString(),
          style: TextStyle(color: AppColors.destructiveForeground),
        ),
      ),
    );
  }

  Widget _buildWeeklyTrend(BuildContext context, List<int> weeklyData) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxBookings = weeklyData.reduce((a, b) => a > b ? a : b);

    return GlassmorphicContainer(
      borderRadius: 12,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Bookings Trend',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.foreground),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final barHeight = maxBookings == 0
                    ? 0.0
                    : (weeklyData[index] / maxBookings) * 100;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: barHeight,
                      width: 20,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      days[index],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedForeground,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularSlots(BuildContext context, List<String> slots) {
    return GlassmorphicContainer(
      borderRadius: 12,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Popular Time Slots',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.foreground),
          ),
          const SizedBox(height: 16),
          if (slots.isEmpty)
            Text(
              "Not enough data.",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.mutedForeground,
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: slots.length,
              separatorBuilder: (context, index) =>
                  const Divider(color: AppColors.border),
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Text(
                    '#${index + 1}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                  ),
                  title: Text(
                    slots[index],
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.foreground,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.destructive.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Peak Hours',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.destructive,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  final Booking booking;
  const _BookingCard({required this.booking});

  Color _getStatusColor(BookingStatus status) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassmorphicContainer(
      borderRadius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.muted,
            child: Icon(Icons.person, size: 20, color: AppColors.foreground),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.userName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  booking.serviceName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateFormat('h:mm a').format(booking.slotStartTime),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(booking.status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  booking.status.name,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _getStatusColor(booking.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          PopupMenuButton<BookingStatus>(
            onSelected: (BookingStatus newStatus) {
              ref
                  .read(orgaAdminDashboardControllerProvider.notifier)
                  .updateBookingStatus(booking.bookingId, newStatus, context);
            },
            icon: const Icon(Icons.more_vert, color: AppColors.mutedForeground),
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<BookingStatus>>[
                  // const PopupMenuItem<BookingStatus>(
                  //   value: BookingStatus.checkedIn,
                  //   child: Text('Mark as Checked-In'),
                  // ),
                  const PopupMenuItem<BookingStatus>(
                    value: BookingStatus.BookingConfirmed,
                    child: Text('Confirm Booking'),
                  ),
                  // const PopupMenuItem<BookingStatus>(
                  //   value: BookingStatus.BookingConfirmed,
                  //   child: Text('BCompleted'),
                  // ),
                  const PopupMenuItem<BookingStatus>(
                    value: BookingStatus.cancelled,
                    child: Text('Cancel Booking'),
                  ),
                ],
          ),
        ],
      ),
    );
  }
}
