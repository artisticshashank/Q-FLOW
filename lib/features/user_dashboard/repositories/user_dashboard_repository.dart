import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:q_flow/core/constants/firebase_constants.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/core/failure.dart';
import 'package:q_flow/core/providers/firebase_providers.dart';
import 'package:q_flow/core/type_def.dart';
import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/category_model.dart';
import 'package:q_flow/models/user_dashboard_stats_model.dart';

final userDashboardRepositoryProvider = Provider((ref) {
  return UserDashboardRepository(firestore: ref.read(firestoreProvider));
});

class UserDashboardRepository {
  final FirebaseFirestore _firestore;
  UserDashboardRepository({required FirebaseFirestore firestore})
    : _firestore = firestore;

  CollectionReference get _bookings =>
      _firestore.collection(FirebaseConstants.bookingsCollection);
  CollectionReference get _categories =>
      _firestore.collection(FirebaseConstants.categoriesCollection);

  Stream<List<Booking>> getUpcomingBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .where('status', whereIn: [BookingStatus.BookingConfirmed.name])
        .orderBy('slotStartTime', descending: false)
        .limit(3)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Stream<List<Booking>> getRecentBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .where(
          'status',
          isEqualTo: [
            BookingStatus.BookingCompleted.name,
            BookingStatus.BookingConfirmed.name,
            BookingStatus.cancelled.name,
            BookingStatus.noShow.name,
            BookingStatus.checkedIn.name,
          ],
        )
        .orderBy('slotStartTime', descending: true)
        .limit(5)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Stream<List<Booking>> getAllUpcomingBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .where(
          'status',
          whereIn: [
            BookingStatus.BookingConfirmed.name,
            BookingStatus.BookingCompleted.name,
          ],
        )
        .orderBy('slotStartTime', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Stream<List<Booking>> getAllCompletedBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: BookingStatus.checkedIn.name)
        .orderBy('slotStartTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Stream<List<Booking>> getAllCancelledBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .where(
          'status',
          whereIn: [BookingStatus.cancelled.name, BookingStatus.noShow.name],
        )
        .orderBy('slotStartTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>))
              .toList(),
        );
  }

  Future<UserDashboardStatsModel> getDashboardStats(String userId) async {
    final allBookingsSnapshot = await _bookings
        .where('userId', isEqualTo: userId)
        .get();
    final totalBookings = allBookingsSnapshot.docs.length;
    final double timeSavedHours = totalBookings * 0.25;

    final completedBookingsSnapshot = await _bookings
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'completed')
        .get();

    double totalRating = 0;
    int bookingsWithRating = 0;

    for (var doc in completedBookingsSnapshot.docs) {
      final booking = Booking.fromMap(doc.data() as Map<String, dynamic>);
      if (booking.rating != null && booking.rating! > 0) {
        totalRating += booking.rating!;
        bookingsWithRating++;
      }
    }

    final averageRating = bookingsWithRating > 0
        ? totalRating / bookingsWithRating
        : 0.0;

    return UserDashboardStatsModel(
      totalBookings: totalBookings,
      averageRating: double.parse(averageRating.toStringAsFixed(1)),
      timeSaved: '${timeSavedHours.toStringAsFixed(1)}h',
    );
  }

  Stream<List<Category>> getQuickServices() {
    return _categories.limit(4).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Category.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  FutureEither<void> rateBooking(String bookingId, double rating) async {
    try {
      await _bookings.doc(bookingId).update({'rating': rating});
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'An error occurred'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  // NEW: Function to cancel a booking
  FutureEither<void> cancelBooking(String bookingId) async {
    try {
      await _bookings.doc(bookingId).update({'status': 'cancelled'});
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'An error occurred'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
