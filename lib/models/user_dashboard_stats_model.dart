class UserDashboardStatsModel {
  final int totalBookings;
  final double averageRating;
  final String timeSaved; // Formatted as a string like "2.5h"

  UserDashboardStatsModel({
    required this.totalBookings,
    required this.averageRating,
    required this.timeSaved,
  });
}