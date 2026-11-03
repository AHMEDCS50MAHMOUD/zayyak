import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/catalog/domain/repositories/catalog_reader.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

class GetCatalogStores implements UseCase<List<Store>, NoParams> {
  const GetCatalogStores(this._reader);
  final CatalogReader _reader;

  @override
  Future<Either<Failure, List<Store>>> call(NoParams params) =>
      _reader.getStores();
}
