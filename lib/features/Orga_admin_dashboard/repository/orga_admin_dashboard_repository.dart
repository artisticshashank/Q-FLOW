import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/intl.dart';
import 'package:q_flow/core/constants/firebase_constants.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/core/failure.dart';
import 'package:q_flow/core/providers/firebase_providers.dart';
import 'package:q_flow/core/type_def.dart';
import 'package:q_flow/models/OrgaDashboardStateMoel.dart';
import 'package:q_flow/models/analytics_model.dart';
import 'package:q_flow/models/booking_model.dart';
import 'package:q_flow/models/organization_model.dart';
import 'package:q_flow/models/service_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

final orgaAdminDashboardRepositoryProvider = Provider((ref) {
  return OrgaAdminDashboardRepository(firestore: ref.read(firestoreProvider));
});

class OrgaAdminDashboardRepository {
  final FirebaseFirestore _firestore;
  OrgaAdminDashboardRepository({required FirebaseFirestore firestore})
    : _firestore = firestore;

  CollectionReference get _services =>
      _firestore.collection(FirebaseConstants.servicesCollection);
  CollectionReference get _bookings =>
      _firestore.collection(FirebaseConstants.bookingsCollection);
  CollectionReference get _organizations =>
      _firestore.collection(FirebaseConstants.organizationsCollection);
  CollectionReference get _scheduleRules =>
      _firestore.collection(FirebaseConstants.scheduleRulesCollection);

  // ... (getServices, getOrganization, getTodayStats, getUpcomingBookings, getTodaysBookings, updateBookingStatus, updateServiceStatus, deleteService, getAnalyticsData remain the same)
  Stream<List<ServiceModel>> getServices(String organizationId) {
    return _services
        .where('organizationId', isEqualTo: organizationId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) =>
                    ServiceModel.fromMap(doc.data() as Map<String, dynamic>),
              )
              .toList();
        });
  }

  FutureEither<Organization> getOrganization() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('Organize_uid') ?? 'org_123';

      final doc = await _organizations.doc(uid).get();
      if (doc.exists) {
        return right(Organization.fromMap(doc.data() as Map<String, dynamic>));
      }
      return left(Failure('Organization not found in database.'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<OrgaDashboardStatsModel> getTodayStats(
    String organizationId,
  ) async {
    try {
      final now = DateTime.now();
      final startOfToday = Timestamp.fromDate(
        DateTime(now.year, now.month, now.day),
      );
      final endOfToday = Timestamp.fromDate(
        DateTime(now.year, now.month, now.day, 23, 59, 59),
      );

      final bookingSnapshot = await _bookings
          .where('organizationId', isEqualTo: organizationId)
          .where('slotStartTime', isGreaterThanOrEqualTo: startOfToday)
          .where('slotStartTime', isLessThanOrEqualTo: endOfToday)
          .get();

      final bookingDocs = bookingSnapshot.docs;
      final totalBookings = bookingDocs.length;

      final checkedInBookings = bookingDocs.where((doc) {
        final status = doc.data() as Map<String, dynamic>;
        return status['status'] == BookingStatus.checkedIn.name;
      }).toList();
      final checkedIn = checkedInBookings.length;

      double totalRevenue = 0;
      if (checkedIn > 0) {
        final serviceIds = checkedInBookings
            .map((doc) => doc['serviceId'] as String)
            .toSet()
            .toList();

        final servicesSnapshot = await _services
            .where(FieldPath.documentId, whereIn: serviceIds)
            .get();
        final priceMap = {
          for (var doc in servicesSnapshot.docs)
            doc.id: (doc.data() as Map<String, dynamic>)['price'] as num,
        };

        for (final bookingDoc in checkedInBookings) {
          final serviceId = bookingDoc['serviceId'];
          totalRevenue += priceMap[serviceId] ?? 0;
        }
      }

      const int waitlist = 0;

      return right(
        OrgaDashboardStatsModel(
          totalBookings: totalBookings,
          checkedIn: checkedIn,
          revenue: totalRevenue,
          waitlist: waitlist,
        ),
      );
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  Stream<List<Booking>> getUpcomingBookings(String organizationId) {
    return _bookings
        .where('organizationId', isEqualTo: organizationId)
        .where('slotStartTime', isGreaterThanOrEqualTo: Timestamp.now())
        .where('status', isEqualTo: BookingStatus.BookingConfirmed.name)
        .orderBy('slotStartTime')
        .limit(3)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>))
              .toList();
        });
  }

  Stream<List<Booking>> getTodaysBookings(String organizationId) {
    final now = DateTime.now();
    final startOfToday = Timestamp.fromDate(
      DateTime(now.year, now.month, now.day),
    );
    final endOfToday = Timestamp.fromDate(
      DateTime(now.year, now.month, now.day, 23, 59, 59),
    );

    return _bookings
        .where('organizationId', isEqualTo: organizationId)
        .where('slotStartTime', isGreaterThanOrEqualTo: startOfToday)
        .where('slotStartTime', isLessThanOrEqualTo: endOfToday)
        .orderBy('slotStartTime')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>))
              .toList();
        });
  }

  FutureEither<void> updateBookingStatus(
    String bookingId,
    BookingStatus newStatus,
  ) async {
    try {
      Map<String, dynamic> updateData = {'status': newStatus.name};
      if (newStatus == BookingStatus.checkedIn) {
        updateData['checkInTime'] = Timestamp.now();
      }

      await _bookings.doc(bookingId).update(updateData);
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Firebase error'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<void> updateServiceStatus(
    String serviceId,
    bool isActive,
  ) async {
    try {
      await _services.doc(serviceId).update({'isActive': isActive});
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Firebase error'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<void> deleteService(String serviceId) async {
    try {
      final batch = _firestore.batch();

      batch.delete(_services.doc(serviceId));

      final rulesQuery = await _scheduleRules
          .where('serviceId', isEqualTo: serviceId)
          .get();
      for (final doc in rulesQuery.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Firebase error'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<AnalyticsModel> getAnalyticsData(String organizationId) async {
    try {
      final allBookingsSnapshot = await _bookings
          .where('organizationId', isEqualTo: organizationId)
          .get();
      final allBookings = allBookingsSnapshot.docs
          .map((doc) => Booking.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      final completedBookings = allBookings
          .where((b) => b.status == BookingStatus.checkedIn && b.rating != null)
          .toList();
      double avgRating = 0;
      if (completedBookings.isNotEmpty) {
        avgRating =
            completedBookings.map((b) => b.rating!).reduce((a, b) => a + b) /
            completedBookings.length;
      }

      int repeatCustomerPercentage = 0;
      if (allBookings.isNotEmpty) {
        final uniqueCustomers = allBookings.map((b) => b.userId).toSet();
        if (uniqueCustomers.length < allBookings.length) {
          repeatCustomerPercentage =
              (((allBookings.length - uniqueCustomers.length) /
                          allBookings.length) *
                      100)
                  .round();
        }
      }

      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final weeklyBookings = allBookings
          .where((b) => b.slotStartTime.isAfter(startOfWeek))
          .toList();
      List<int> weeklyCounts = List.filled(7, 0);
      for (var booking in weeklyBookings) {
        weeklyCounts[booking.slotStartTime.weekday - 1]++;
      }

      final timeSlotCounts = <String, int>{};
      for (var booking in allBookings) {
        final timeSlot = DateFormat('h:00 a').format(booking.slotStartTime);
        timeSlotCounts[timeSlot] = (timeSlotCounts[timeSlot] ?? 0) + 1;
      }
      final sortedTimeSlots = timeSlotCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final popularTimeSlots = sortedTimeSlots
          .take(3)
          .map((e) => e.key)
          .toList();

      return right(
        AnalyticsModel(
          averageRating: avgRating,
          repeatCustomerPercentage: repeatCustomerPercentage,
          weeklyBookingCounts: weeklyCounts,
          popularTimeSlots: popularTimeSlots,
        ),
      );
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  // NEW: Get a single booking by its QR code data
  FutureEither<Booking> getBookingByQrCode(String qrCodeData) async {
    try {
      final querySnapshot = await _bookings
          .where('qrCodeData', isEqualTo: qrCodeData)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final booking = Booking.fromMap(
          querySnapshot.docs.first.data() as Map<String, dynamic>,
        );
        return right(booking);
      } else {
        return left(Failure('Booking not found.'));
      }
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
