import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/stores/data/datasources/store_remote_datasource.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';
import 'package:zayyak/features/stores/domain/repositories/store_repository.dart';

class StoreRepositoryImpl implements StoreRepository {
  const StoreRepositoryImpl(this._remote);
  final StoreRemoteDataSource _remote;

  @override
  Future<Either<Failure, Store?>> getMyStore() =>
      guardCall<Store?>(_remote.getMyStore);

  @override
  Future<Either<Failure, Unit>> registerStore({
    required String name,
    required String slug,
    required String city,
    required String phone,
    String? whatsappNumber,
    String? description,
  }) =>
      guardCall(() async {
        await _remote.registerStore(
          name: name,
          slug: slug,
          city: city,
          phone: phone,
          whatsappNumber: whatsappNumber,
          description: description,
        );
        return unit;
      });
}
