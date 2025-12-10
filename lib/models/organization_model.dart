import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/models/address_model.dart';
import 'package:q_flow/models/category_model.dart';

class Organization {
  final String organizationId;
  final String name;
  final String? description;
  final String addressId;
  final String contactEmail;
  final String contactPhone;
  final String? logoUrl;
  final double averageRating;
  final bool isVerified;
  final OrgStatus status;
  final DateTime createdAt;
  final int categoryId;

  final Address? address;
  final Category? category;

  Organization({
    required this.organizationId,
    required this.name,
    this.description,
    required this.categoryId,
    required this.addressId,
    required this.contactEmail,
    required this.contactPhone,
    this.logoUrl,
    required this.averageRating,
    required this.isVerified,
    required this.status,
    required this.createdAt,
    this.address,
    this.category,
  });

  factory Organization.fromMap(Map<String, dynamic> map) {
    return Organization(
      organizationId: map['organizationId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'],
      categoryId: map['categoryId'] ?? 0,
      addressId: map['addressId'] ?? '',
      contactEmail: map['contactEmail'] ?? '',
      contactPhone: map['contactPhone'] ?? '',
      logoUrl: map['logoUrl'],
      averageRating: (map['averageRating'] as num? ?? 0).toDouble(),
      isVerified: map['isVerified'] ?? false,
      status: OrgStatus.values.firstWhere(
        (e) => e.toString() == 'OrgStatus.${map['status']}',
        orElse: () => OrgStatus.inactive,
      ),      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      address: null,
      category: null,
    );
  }

  Organization copyWith({
    String? organizationId,
    String? name,
    String? description,
    String? addressId,
    String? contactEmail,
    String? contactPhone,
    String? logoUrl,
    double? averageRating,
    bool? isVerified,
    OrgStatus? status,
    DateTime? createdAt,
    int? categoryId,
    Address? address,
    Category? category,
  }) {
    return Organization(
      organizationId: organizationId ?? this.organizationId,
      name: name ?? this.name,
      description: description ?? this.description,
      addressId: addressId ?? this.addressId,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      logoUrl: logoUrl ?? this.logoUrl,
      averageRating: averageRating ?? this.averageRating,
      isVerified: isVerified ?? this.isVerified,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      categoryId: categoryId ?? this.categoryId,
      address: address ?? this.address,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'organizationId': organizationId,
      'name': name,
      'description': description,
      'categoryId': categoryId,
      'addressId': addressId,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'logoUrl': logoUrl,
      'averageRating': averageRating,
      'isVerified': isVerified,
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
