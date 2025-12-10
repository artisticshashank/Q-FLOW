
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/features/user_dashboard/repositories/user_dashboard_repository.dart';

import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/category_model.dart';
import 'package:q_flow/models/user_dashboard_stats_model.dart';


final userDashboardControllerProvider = Provider((ref) {
  final repo = ref.watch(userDashboardRepositoryProvider);
  return UserDashboardController(userDashboardRepository: repo);
});

// ... (other providers remain the same)
final upcomingBookingsProvider = StreamProvider.family<List<Booking>, String>((ref, userId) {
  return ref.watch(userDashboardControllerProvider).getUpcomingBookings(userId);
});
final recentBookingsProvider = StreamProvider.family<List<Booking>, String>((ref, userId) {
  return ref.watch(userDashboardControllerProvider).getRecentBookings(userId);
});
final allUpcomingBookingsProvider = StreamProvider.family<List<Booking>, String>((ref, userId) {
  return ref.watch(userDashboardControllerProvider).getAllUpcomingBookings(userId);
});
final allCompletedBookingsProvider = StreamProvider.family<List<Booking>, String>((ref, userId) {
  return ref.watch(userDashboardControllerProvider).getAllCompletedBookings(userId);
});
final allCancelledBookingsProvider = StreamProvider.family<List<Booking>, String>((ref, userId) {
  return ref.watch(userDashboardControllerProvider).getAllCancelledBookings(userId);
});
final dashboardStatsProvider = FutureProvider.family<UserDashboardStatsModel, String>((ref, userId) {
  return ref.watch(userDashboardControllerProvider).getDashboardStats(userId);
});
final quickServicesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(userDashboardControllerProvider).getQuickServices();
});

class UserDashboardController {
  final UserDashboardRepository _userDashboardRepository;
  UserDashboardController({required UserDashboardRepository userDashboardRepository}) : _userDashboardRepository = userDashboardRepository;

  Stream<List<Booking>> getUpcomingBookings(String userId) => _userDashboardRepository.getUpcomingBookings(userId);
  Stream<List<Booking>> getRecentBookings(String userId) => _userDashboardRepository.getRecentBookings(userId);
  Future<UserDashboardStatsModel> getDashboardStats(String userId) => _userDashboardRepository.getDashboardStats(userId);
  Stream<List<Category>> getQuickServices() => _userDashboardRepository.getQuickServices();
  Stream<List<Booking>> getAllUpcomingBookings(String userId) => _userDashboardRepository.getAllUpcomingBookings(userId);
  Stream<List<Booking>> getAllCompletedBookings(String userId) => _userDashboardRepository.getAllCompletedBookings(userId);
  Stream<List<Booking>> getAllCancelledBookings(String userId) => _userDashboardRepository.getAllCancelledBookings(userId);

  Future<void> rateBooking(String bookingId, double rating, BuildContext context) async {
    final res = await _userDashboardRepository.rateBooking(bookingId, rating);
    res.fold(
      (l) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${l.message}'))),
      (r) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thank you for your feedback!'))),
    );
  }

  // NEW: Method to cancel a booking
  Future<void> cancelBooking(String bookingId, BuildContext context) async {
    final res = await _userDashboardRepository.cancelBooking(bookingId);
    res.fold(
      (l) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${l.message}'))),
      (r) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking cancelled successfully.'))),
    );
  }
}
