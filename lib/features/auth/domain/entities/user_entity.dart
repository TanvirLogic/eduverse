import 'package:equatable/equatable.dart';

/// Represents the Authenticated User in the domain layer.
class UserEntity extends Equatable {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? token;
  final String? refreshToken;
  final String? phone;
  final String? avatarUrl;
  final String? city;
  final int? role;
  final bool? emailVerified;
  final bool? phoneVerified;

  const UserEntity({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.token,
    this.refreshToken,
    this.phone,
    this.avatarUrl,
    this.city,
    this.role,
    this.emailVerified,
    this.phoneVerified,
  });

  /// Helper to get full name
  String get fullName => '$firstName $lastName'.trim();

  @override
  List<Object?> get props => [
        id,
        email,
        firstName,
        lastName,
        token,
        refreshToken,
        phone,
        avatarUrl,
        city,
        role,
        emailVerified,
        phoneVerified,
      ];
}
