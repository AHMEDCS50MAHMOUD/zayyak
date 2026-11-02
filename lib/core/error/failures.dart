import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'حدث خطأ في الخادم، حاول مرة أخرى']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'تعذر تسجيل الدخول']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'ليست لديك صلاحية لهذا الإجراء']);
}
