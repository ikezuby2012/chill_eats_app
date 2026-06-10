import 'package:uber_eats/core/models/address_dto.dart';
import 'package:uber_eats/core/models/user_role.dart';

class AppUser {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String fullName;
  final bool isActive;
  final bool isVerified;
  final int? roleId;
  final String? userRole;
  final DateTime? lastLogin;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? createdById;
  final List<AddressDto>? addresses;
  final UserRole role;
  final String accessToken;
  final String refreshToken;

  AppUser({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.isActive,
    required this.isVerified,
    required this.role,
    this.roleId,
    this.userRole,
    this.lastLogin,
    this.createdAt,
    this.updatedAt,
    this.createdById,
    this.addresses,
    required this.accessToken,
    required this.refreshToken,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    List<AddressDto>? parsedAddresses;
    if (json['addresses'] != null) {
      parsedAddresses = (json['addresses'] as List)
          .map(
            (addressJson) =>
                AddressDto.fromJson(addressJson as Map<String, dynamic>),
          )
          .toList();
    }

    return AppUser(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      fullName:
          json['fullName'] ??
          '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      isActive: json['isActive'] ?? false,
      isVerified: json['isVerified'] ?? false,
      roleId: json['roleId'],
      userRole: json['userRole'],
      role: UserRoleX.fromString(json['role'] ?? 'User'),
      // DateTime parsing checks if the key is present, then parses the string
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      createdById: json['createdById'],
      addresses: parsedAddresses,
      accessToken: "",
      refreshToken: "",
    );
  }

  factory AppUser.fromTokenPayload(
    Map<String, dynamic> json, {
    required String accessToken,
    required String refreshToken,
  }) {
    List<AddressDto>? parsedAddresses;
    if (json['addresses'] != null) {
      parsedAddresses = (json['addresses'] as List)
          .map(
            (addressJson) =>
                AddressDto.fromJson(addressJson as Map<String, dynamic>),
          )
          .toList();
    }

    return AppUser(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      fullName:
          json['fullName'] ??
          '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      isActive: json['isActive'] ?? false,
      isVerified: json['isVerified'] ?? false,
      roleId: json['roleId'],
      userRole: json['roleName'],
      role: UserRoleX.fromString(json['role'] ?? 'User'),
      // DateTime parsing checks if the key is present, then parses the string
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      createdById: json['createdById'] ?? "",
      addresses: parsedAddresses,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'isActive': isActive,
      'isVerified': isVerified,
      'roleId': roleId,
      'userRole': userRole,
      'lastLogin': lastLogin?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'createdById': createdById,
      'addresses': addresses?.map((address) => address.toJson()).toList(),
    };
  }
}
