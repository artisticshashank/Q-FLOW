class TimeSlot {
  final DateTime startTime;
  final DateTime endTime;
  final int availableSpots;

  TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.availableSpots,
  });
}
