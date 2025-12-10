import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/features/user_dashboard/controller/user_dashboard_controller.dart';
import 'package:q_flow/features/user_dashboard/repositories/booking_flow_repository.dart';

import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/models/timeslot_model.dart';
import 'package:uuid/uuid.dart';

// Provider to get available slots for a given service and date
final availableSlotsProvider =
    FutureProvider.family<
      List<TimeSlot>,
      ({ServiceModel service, DateTime date})
    >((ref, params) {
      final repo = ref.watch(bookingFlowRepositoryProvider);
      return repo.getAvailableSlots(params.service, params.date);
    });

final bookingFlowControllerProvider =
    StateNotifierProvider<BookingFlowController, bool>((ref) {
      return BookingFlowController(
        bookingFlowRepository: ref.watch(bookingFlowRepositoryProvider),
        ref: ref,
      );
    });

class BookingFlowController extends StateNotifier<bool> {
  final BookingFlowRepository _bookingFlowRepository;
  final Ref _ref;

  BookingFlowController({
    required BookingFlowRepository bookingFlowRepository,
    required Ref ref,
  }) : _bookingFlowRepository = bookingFlowRepository,
       _ref = ref,
       super(false);

  Future<Booking?> createBooking({
    required BuildContext context,
    required ServiceModel service,
    required TimeSlot slot,
    required String userId,
    required String userName,
    required String organizationName,
    String? notes,
  }) async {
    state = true;
    final booking = Booking(
      bookingId: const Uuid().v4(),
      userId: userId,
      userName: userName,
      serviceId: service.id,
      serviceName: service.name,
      organizationId: service.organizationId,
      organizationName: organizationName,
      slotStartTime: slot.startTime,
      slotEndTime: slot.endTime,
      status: BookingStatus.BookingCompleted,
      qrCodeData: const Uuid().v4().substring(0, 8), // Simple QR data
      createdAt: DateTime.now(),
    );

    final res = await _bookingFlowRepository.createBooking(booking);
    state = false;

    return res.fold(
      (l) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.message)));
        return null;
      },
      (r) {
        _ref.invalidate(dashboardStatsProvider(userId));
        _ref.invalidate(upcomingBookingsProvider(userId));
        _ref.invalidate(recentBookingsProvider(userId));
        return r;
      },
    );
  }
}
