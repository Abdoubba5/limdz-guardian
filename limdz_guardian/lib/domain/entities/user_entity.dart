import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String phone;
  final String fullName;
  final String? fullNameAr;
  final String? avatarUrl;
  final String safetyMode;
  final bool isVerified;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastSeenAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.phone,
    required this.fullName,
    this.fullNameAr,
    this.avatarUrl,
    this.safetyMode = 'default',
    this.isVerified = false,
    this.isActive = true,
    required this.createdAt,
    this.lastSeenAt,
  });

  @override
  List<Object?> get props => [id, email, phone, fullName, safetyMode];
}
