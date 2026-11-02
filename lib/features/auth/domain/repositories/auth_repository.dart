import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/auth/domain/entities/app_user.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, AppUser>> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  });

  Future<Either<Failure, Unit>> signOut();

  Future<Either<Failure, AppUser?>> getCurrentUser();
}
