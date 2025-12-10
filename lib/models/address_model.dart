class Address {
  final String addressId;
  final String streetLine1;
  final String? streetLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final double latitude;
  final double longitude;

  Address({
    required this.addressId,
    required this.streetLine1,
    this.streetLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      addressId: json['address_id'],
      streetLine1: json['street_line_1'],
      streetLine2: json['street_line_2'],
      city: json['city'],
      state: json['state'],
      postalCode: json['postal_code'],
      country: json['country'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address_id': addressId,
      'street_line_1': streetLine1,
      'street_line_2': streetLine2,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      addressId: map['address_id'],
      streetLine1: map['street_line_1'],
      streetLine2: map['street_line_2'],
      city: map['city'],
      state: map['state'],
      postalCode: map['postal_code'],
      country: map['country'],
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'address_id': addressId,
      'street_line_1': streetLine1,
      'street_line_2': streetLine2,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}