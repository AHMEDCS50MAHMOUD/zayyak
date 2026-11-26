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
  if (message.contains('insufficient stock')) {
    return const ServerFailure('الكمية المطلوبة غير متوفرة لأحد المنتجات');
  }
  if (message.contains('invalid coupon')) {
    return const ServerFailure('كود الخصم غير صالح أو منتهي');
  }
  if (message.contains('below coupon minimum')) {
    return const ServerFailure('قيمة الطلب أقل من الحد الأدنى لكود الخصم');
  }
  if (message.contains('unavailable') || message.contains('variant not found')) {
    return const ServerFailure('أحد المنتجات لم يعد متاحاً، حدّث السلة');
  }
  if (message.contains('order is closed')) {
    return const ServerFailure('لا يمكن تعديل هذا الطلب');
  }
  if (message.contains('coupons_code_format')) {
    return const ServerFailure(
      'الكود من 3 إلى 20 خانة: حروف إنجليزية وأرقام و - _ فقط',
    );
  }
  if (message.contains('coupons_percent_max')) {
    return const ServerFailure('نسبة الخصم لا تزيد عن 100%');
  }
  if (message.contains('coupons_max_uses_positive')) {
    return const ServerFailure('عدد مرات الاستخدام يجب أن يكون 1 أو أكثر');
  }
  if (message.contains('date range too long')) {
    return const ServerFailure('الفترة المختارة أطول من سنة، اختر فترة أقصر');
  }
  if (message.contains('invalid date range')) {
    return const ServerFailure('الفترة المختارة غير صحيحة');
  }
  if (message.contains('plans_name_key')) {
    return const ServerFailure('اسم الباقة مستخدم بالفعل');
  }
  if (e.code == '23505' && message.contains('coupons')) {
    return const ServerFailure('هذا الكود موجود بالفعل في متجرك');
  }
  return ServerFailure(e.message);
}
