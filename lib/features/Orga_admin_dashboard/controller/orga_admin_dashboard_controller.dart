import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/features/Orga_admin_dashboard/repository/orga_admin_dashboard_repository.dart';
import 'package:q_flow/models/OrgaDashboardStateMoel.dart';
import 'package:q_flow/models/analytics_model.dart';
import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/organization_model.dart';
import 'package:q_flow/models/service_model.dart';

final organizationProvider = StateProvider<Organization?>((ref) => null);
final serviceToEditProvider = StateProvider<ServiceModel?>((ref) => null);

final orgaAdminDashboardControllerProvider =
    StateNotifierProvider<OrgaAdminDashboardController, bool>((ref) {
  return OrgaAdminDashboardController(
    orgaAdminDashboardRepository: ref.watch(
      orgaAdminDashboardRepositoryProvider,
    ),
    ref: ref,
  );
});

final getServicesProvider = StreamProvider.family<List<ServiceModel>, String>((ref, organizationId) {
  final controller = ref.watch(orgaAdminDashboardControllerProvider.notifier);
  return controller.getServices(organizationId);
});

final getTodayStatsProvider = FutureProvider.family<OrgaDashboardStatsModel, String>((ref, organizationId) {
  final controller = ref.watch(orgaAdminDashboardControllerProvider.notifier);
  return controller.getTodayStats(organizationId);
});

final getUpcomingBookingsProvider = StreamProvider.family<List<Booking>, String>((ref, organizationId) {
  final controller = ref.watch(orgaAdminDashboardControllerProvider.notifier);
  return controller.getUpcomingBookings(organizationId);
});

final getTodaysBookingsProvider = StreamProvider.family<List<Booking>, String>((ref, organizationId) {
  final controller = ref.watch(orgaAdminDashboardControllerProvider.notifier);
  return controller.getTodaysBookings(organizationId);
});

final getAnalyticsProvider = FutureProvider.family<AnalyticsModel, String>((ref, organizationId) {
  final controller = ref.watch(orgaAdminDashboardControllerProvider.notifier);
  return controller.getAnalyticsData(organizationId);
});

class OrgaAdminDashboardController extends StateNotifier<bool> {
  final OrgaAdminDashboardRepository _orgaAdminDashboardRepository;
  final Ref _ref;

  OrgaAdminDashboardController({
    required OrgaAdminDashboardRepository orgaAdminDashboardRepository,
    required Ref ref,
  })  : _orgaAdminDashboardRepository = orgaAdminDashboardRepository,
        _ref = ref,
        super(false);

  Future<void> getOrganization() async {
    state = true;
    final result = await _orgaAdminDashboardRepository.getOrganization();
    state = false;
    result.fold(
      (l) {
        print('Error fetching organization: ${l.message}');
      },
      (organization) {
        _ref.read(organizationProvider.notifier).state = organization;
      },
    );
  }

  Stream<List<ServiceModel>> getServices(String organizationId) {
    return _orgaAdminDashboardRepository.getServices(organizationId);
  }

  Future<OrgaDashboardStatsModel> getTodayStats(String organizationId) async {
    final res = await _orgaAdminDashboardRepository.getTodayStats(organizationId);
    return res.fold((l) => throw l.message, (r) => r);
  }

  Stream<List<Booking>> getUpcomingBookings(String organizationId) {
    return _orgaAdminDashboardRepository.getUpcomingBookings(organizationId);
  }

  Stream<List<Booking>> getTodaysBookings(String organizationId) {
    return _orgaAdminDashboardRepository.getTodaysBookings(organizationId);
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus newStatus, BuildContext context) async {
    final res = await _orgaAdminDashboardRepository.updateBookingStatus(bookingId, newStatus);
    res.fold((l) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${l.message}')));
    }, (r) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status updated successfully!')));
    });
  }

  Future<void> updateServiceStatus(String serviceId, bool isActive) async {
    final res = await _orgaAdminDashboardRepository.updateServiceStatus(serviceId, isActive);
    res.fold((l) => print("Error updating service status: ${l.message}"), (r) => print("Service status updated"));
  }

  Future<void> deleteService(String serviceId, BuildContext context) async {
    state = true;
    final res = await _orgaAdminDashboardRepository.deleteService(serviceId);
    state = false;
    res.fold(
      (l) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${l.message}'))),
      (r) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service deleted successfully!'))),
    );
  }

  Future<AnalyticsModel> getAnalyticsData(String organizationId) async {
    final res = await _orgaAdminDashboardRepository.getAnalyticsData(organizationId);
    return res.fold((l) => throw l.message, (r) => r);
  }

  // NEW: Scan a QR code and check in the booking
  Future<Booking?> scanAndCheckInBooking(String qrCodeData) async {
    state = true;
    final bookingRes = await _orgaAdminDashboardRepository.getBookingByQrCode(qrCodeData);
    state = false;

    return await bookingRes.fold(
      (l) {
        print(l.message);
        return null;
      },
      (booking) async {
        // Automatically set status to completed upon successful scan
        final updateRes = await _orgaAdminDashboardRepository.updateBookingStatus(booking.bookingId, BookingStatus.checkedIn);
        return updateRes.fold(
          (l) {
            print(l.message);
            return null;
          },
          (r) => booking,
        );
      },
    );
  }
}