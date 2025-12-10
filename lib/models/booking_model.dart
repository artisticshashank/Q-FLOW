
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:q_flow/core/enums/enums.dart';

class Booking {
  final String bookingId;
  final String userId;
  final String userName;
  final String serviceId;
  final String serviceName;
  final String organizationId;
  final String organizationName;
  final DateTime slotStartTime;
  final DateTime slotEndTime;
  final BookingStatus status;
  final String qrCodeData;
  final DateTime? checkInTime;
  final DateTime createdAt;
  final double? rating;

  Booking({
    required this.bookingId,
    required this.userId,
    required this.userName,
    required this.serviceId,
    required this.serviceName,
    required this.organizationId,
    required this.organizationName,
    required this.slotStartTime,
    required this.slotEndTime,
    required this.status,
    required this.qrCodeData,
    this.checkInTime,
    required this.createdAt,
    this.rating,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      bookingId: map['bookingId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'N/A',
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? 'N/A',
      organizationId: map['organizationId'] ?? '',
      organizationName: map['organizationName'] ?? 'N/A',
      slotStartTime: map['slotStartTime'] != null ? (map['slotStartTime'] as Timestamp).toDate() : DateTime.now(),
      slotEndTime: map['slotEndTime'] != null ? (map['slotEndTime'] as Timestamp).toDate() : DateTime.now(),
      // FIX: Robustly parse status from string to enum, ignoring case.
      status: BookingStatus.values.firstWhere(
        (e) => e.name.toLowerCase() == (map['status'] as String? ?? '').toLowerCase(),
        orElse: () => BookingStatus.cancelled,
      ),
      qrCodeData: map['qrCodeData'] ?? '',
      checkInTime: map['checkInTime'] != null ? (map['checkInTime'] as Timestamp).toDate() : null,
      createdAt: map['createdAt'] != null ? (map['createdAt'] as Timestamp).toDate() : DateTime.now(),
      rating: (map['rating'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'userId': userId,
      'userName': userName,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'slotStartTime': Timestamp.fromDate(slotStartTime),
      'slotEndTime': Timestamp.fromDate(slotEndTime),
      // FIX: Use .name to get the lowercase string representation of the enum.
      'status': status.name,
      'qrCodeData': qrCodeData,
      'checkInTime': checkInTime != null ? Timestamp.fromDate(checkInTime!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'rating': rating,
    };
  }

  String toJson() => json.encode(toMap());

  factory Booking.fromJson(String source) =>
      Booking.fromMap(json.decode(source));
      
}
