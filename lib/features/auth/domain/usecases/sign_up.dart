import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/auth/domain/entities/app_user.dart';
import 'package:zayyak/features/auth/domain/repositories/auth_repository.dart';

class SignUp implements UseCase<AppUser, SignUpParams> {
  const SignUp(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(SignUpParams params) {
    return _repository.signUp(
      email: params.email.trim().toLowerCase(),
      password: params.password,
      fullName: params.fullName.trim(),
      phone: params.phone.trim(),
    );
  }
}

class SignUpParams extends Equatable {
  const SignUpParams({
    required this.email,
    required this.password,
    required this.fullName,
    required this.phone,
  });

  final String email;
  final String password;
  final String fullName;
  final String phone;

  @override
  List<Object?> get props => [email, password, fullName, phone];
}
