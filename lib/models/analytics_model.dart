class AnalyticsModel {
  final double averageRating;
  final int repeatCustomerPercentage;
  final List<int> weeklyBookingCounts; // [Mon, Tue, Wed, Thu, Fri, Sat, Sun]
  final List<String> popularTimeSlots; // Top 3 time slots as formatted strings

  AnalyticsModel({
    required this.averageRating,
    required this.repeatCustomerPercentage,
    required this.weeklyBookingCounts,
    required this.popularTimeSlots,
  });
}