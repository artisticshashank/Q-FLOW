import 'package:q_flow/core/enums/enums.dart';

class OrgAdmin {
  factory OrgAdmin.fromMap(Map<String, dynamic> map) {
    return OrgAdmin(
      orgAdminId: map['org_admin_id'],
      organizationId: map['organization_id'],
      firstName: map['first_name'],
      lastName: map['last_name'],
      email: map['email'],
      role: AdminRole.values.firstWhere(
        (e) => e.toString() == 'AdminRole.${map['role']}',
      ),
      isActive: map['is_active'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
  final String orgAdminId;
  final String organizationId;
  final String firstName;
  final String? lastName;
  final String email;
  final AdminRole role;
  final bool isActive;
  final DateTime createdAt;

  OrgAdmin({
    required this.orgAdminId,
    required this.organizationId,
    required this.firstName,
    this.lastName,
    required this.email,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  factory OrgAdmin.fromJson(Map<String, dynamic> json) {
    return OrgAdmin(
      orgAdminId: json['org_admin_id'],
      organizationId: json['organization_id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      role: AdminRole.values.firstWhere(
        (e) => e.toString() == 'AdminRole.${json['role']}',
      ),
      isActive: json['is_active'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'org_admin_id': orgAdminId,
      'organization_id': organizationId,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'role': role.toString().split('.').last,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'org_admin_id': orgAdminId,
      'organization_id': organizationId,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'role': role.toString().split('.').last,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
