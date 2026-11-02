import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

abstract interface class StoreRepository {
  Future<Either<Failure, Store?>> getMyStore();

  Future<Either<Failure, Unit>> registerStore({
    required String name,
    required String slug,
    required String city,
    required String phone,
    String? whatsappNumber,
    String? description,
  });
}
