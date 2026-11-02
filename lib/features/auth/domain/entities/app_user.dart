import 'package:equatable/equatable.dart';
import 'package:zayyak/features/auth/domain/entities/user_role.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.role,
    this.phone,
  });

  final String id;
  final String fullName;
  final String? phone;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
  bool get isStoreOwner => role == UserRole.storeOwner;

  @override
  List<Object?> get props => [id, fullName, phone, role];
}
