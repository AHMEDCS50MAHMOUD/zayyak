import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/admin/domain/entities/admin_store.dart';
import 'package:zayyak/features/admin/domain/entities/plan.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

abstract interface class StoreModerationRepository {
  Future<Either<Failure, List<AdminStore>>> getStores();

  Future<Either<Failure, List<Plan>>> getPlans();

  Future<Either<Failure, Unit>> approveStore({
    required String storeId,
    required String planId,
  });

  Future<Either<Failure, Unit>> setStoreStatus({
    required String storeId,
    required StoreStatus status,
  });
}
