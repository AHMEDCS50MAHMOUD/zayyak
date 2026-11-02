import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:zayyak/features/auth/domain/entities/app_user.dart';
import 'package:zayyak/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  }) =>
      _guard(() => _remote.signIn(email: email, password: password));

  @override
  Future<Either<Failure, AppUser>> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) =>
      _guard(
        () => _remote.signUp(
          email: email,
          password: password,
          fullName: fullName,
          phone: phone,
        ),
      );

  @override
  Future<Either<Failure, Unit>> signOut() => _guard(() async {
        await _remote.signOut();
        return unit;
      });

  @override
  Future<Either<Failure, AppUser?>> getCurrentUser() =>
      _guard<AppUser?>(_remote.getCurrentUser);

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AuthException catch (e) {
      return Left(AuthFailure(_arabicAuthMessage(e.message)));
    } on PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  String _arabicAuthMessage(String message) {
    final m = message.toLowerCase();
    if (m.contains('invalid login credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
    }
    if (m.contains('already registered')) {
      return 'هذا البريد الإلكتروني مسجل بالفعل';
    }
    if (m.contains('password')) {
      return 'كلمة المرور ضعيفة، جرّب كلمة أقوى';
    }
    return message;
  }
}
