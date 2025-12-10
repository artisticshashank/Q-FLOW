class UserModel {
  final String userId;
  final String firstName;
  final String? lastName;
  final String email;
  final String phoneNumber;
  // passwordHash should not be stored in the client app model.
  // It's handled by the backend during authentication.
  final DateTime createdAt;

  UserModel({
    required this.userId,
    required this.firstName,
    this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      phoneNumber: json['phone_number'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone_number': phoneNumber,
      'created_at': createdAt.toIso8601String(),
    };
  }
}