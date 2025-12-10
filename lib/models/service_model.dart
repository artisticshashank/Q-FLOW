import 'dart:convert';

class ServiceModel {
  final String id;
  final String organizationId;
  final String name;
  final String description;
  final String category;
  final double price;
  final int duration;
  final String priceType;
  final int capacity;
  final int bufferTime;
  final bool isActive;
  final String imageUrl;
  // NEW FIELDS
  final String cancellationPolicy;
  final int advanceBookingHours;
  final bool allowWaitlist;
  final bool requireDeposit;
  final List<String> tags;

  ServiceModel({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.duration,
    required this.priceType,
    required this.capacity,
    required this.bufferTime,
    required this.isActive,
    required this.imageUrl,
    // NEW FIELDS
    required this.cancellationPolicy,
    required this.advanceBookingHours,
    required this.allowWaitlist,
    required this.requireDeposit,
    required this.tags,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'organizationId': organizationId,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'duration': duration,
      'priceType': priceType,
      'capacity': capacity,
      'bufferTime': bufferTime,
      'isActive': isActive,
      'imageUrl': imageUrl,
      'cancellationPolicy': cancellationPolicy,
      'advanceBookingHours': advanceBookingHours,
      'allowWaitlist': allowWaitlist,
      'requireDeposit': requireDeposit,
      'tags': tags,
    };
  }

  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      id: map['id'] ?? '',
      organizationId: map['organizationId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      duration: map['duration'] ?? 0,
      priceType: map['priceType'] ?? 'fixed',
      capacity: map['capacity'] ?? 0,
      bufferTime: map['bufferTime'] ?? 0,
      isActive: map['isActive'] ?? false,
      imageUrl: map['imageUrl'] ?? '',
      cancellationPolicy: map['cancellationPolicy'] ?? '',
      advanceBookingHours: map['advanceBookingHours'] ?? 24,
      allowWaitlist: map['allowWaitlist'] ?? false,
      requireDeposit: map['requireDeposit'] ?? false,
      tags: List<String>.from(map['tags'] ?? []),
    );
  }

    factory ServiceModel.fromJson(String source) =>
      ServiceModel.fromMap(json.decode(source));

   
  String toJson() => json.encode(toMap());

}
