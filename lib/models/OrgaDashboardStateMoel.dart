class OrgaDashboardStatsModel {
  final int totalBookings;
  final int checkedIn;
  final double revenue;
  final int waitlist;

  OrgaDashboardStatsModel({
    required this.totalBookings,
    required this.checkedIn,
    required this.revenue,
    required this.waitlist,
  });
}