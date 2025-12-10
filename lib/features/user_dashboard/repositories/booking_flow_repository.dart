

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:q_flow/core/constants/firebase_constants.dart';
import 'package:q_flow/core/failure.dart';
import 'package:q_flow/core/providers/firebase_providers.dart';
import 'package:q_flow/core/type_def.dart';
import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/models/timeslot_model.dart';

final bookingFlowRepositoryProvider = Provider((ref) {
  return BookingFlowRepository(firestore: ref.watch(firestoreProvider));
});

class BookingFlowRepository {
  final FirebaseFirestore _firestore;
  BookingFlowRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  CollectionReference get _bookings => _firestore.collection(FirebaseConstants.bookingsCollection);
  CollectionReference get _scheduleRules => _firestore.collection(FirebaseConstants.scheduleRulesCollection);

  Future<List<TimeSlot>> getAvailableSlots(ServiceModel service, DateTime date) async {
    final List<TimeSlot> slots = [];
    final dayOfWeek = date.weekday; // Monday = 1, Sunday = 7

    // 1. Get the schedule rule for the service on the selected day
    final scheduleQuery = await _scheduleRules
        .where('serviceId', isEqualTo: service.id)
        .where('dayOfWeek', isEqualTo: dayOfWeek)
        .limit(1)
        .get();

    if (scheduleQuery.docs.isEmpty) {
      return []; // No schedule for this day
    }

    final scheduleData = scheduleQuery.docs.first.data() as Map<String, dynamic>;
    final openingTimeParts = (scheduleData['openingTime'] as String).split(':');
    final closingTimeParts = (scheduleData['closingTime'] as String).split(':');
    
    final openingTime = DateTime(date.year, date.month, date.day, int.parse(openingTimeParts[0]), int.parse(openingTimeParts[1]));
    final closingTime = DateTime(date.year, date.month, date.day, int.parse(closingTimeParts[0]), int.parse(closingTimeParts[1]));

    // 2. Get all existing bookings for that day
    final startOfDay = Timestamp.fromDate(DateTime(date.year, date.month, date.day));
    final endOfDay = Timestamp.fromDate(DateTime(date.year, date.month, date.day, 23, 59, 59));
    
    final bookingsQuery = await _bookings
        .where('serviceId', isEqualTo: service.id)
        .where('slotStartTime', isGreaterThanOrEqualTo: startOfDay)
        .where('slotStartTime', isLessThanOrEqualTo: endOfDay)
        .get();
        
    final existingBookings = bookingsQuery.docs.map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>)).toList();

    // 3. Generate time slots and check for availability
    DateTime currentTime = openingTime;
    while (currentTime.add(Duration(minutes: service.duration)).isBefore(closingTime)) {
      final slotEndTime = currentTime.add(Duration(minutes: service.duration));
      
      final bookingsInSlot = existingBookings.where((b) => b.slotStartTime == currentTime).length;
      final availableSpots = service.capacity - bookingsInSlot;

      if (availableSpots > 0) {
        slots.add(TimeSlot(startTime: currentTime, endTime: slotEndTime, availableSpots: availableSpots));
      }
      
      currentTime = slotEndTime.add(Duration(minutes: service.bufferTime));
    }

    return slots;
  }

  FutureEither<Booking> createBooking(Booking booking) async {
    try {
      await _bookings.doc(booking.bookingId).set(booking.toMap());
      return right(booking);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Firebase error'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}

