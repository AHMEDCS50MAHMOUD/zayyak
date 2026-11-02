import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/core/error/failures.dart';

/// Runs a remote call and converts thrown errors into a [Failure].
Future<Either<Failure, T>> guardCall<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on PostgrestException catch (e) {
    return Left(_fromPostgrest(e));
  } on StorageException catch (e) {
    return Left(ServerFailure('تعذر رفع الصورة: ${e.message}'));
  } catch (_) {
    return const Left(ServerFailure());
  }
}

Failure _fromPostgrest(PostgrestException e) {
  final message = e.message.toLowerCase();
  if (message.contains('forbidden') || e.code == '42501') {
    return const PermissionFailure();
  }
  if (message.contains('store already registered')) {
    return const ServerFailure('لديك طلب متجر مسجل بالفعل');
  }
  if (message.contains('at least one variant')) {
    return const ServerFailure('أضف مقاساً ولوناً واحداً على الأقل');
  }
  return ServerFailure(e.message);
}
