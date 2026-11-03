import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/domain/repositories/catalog_reader.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

class CatalogRepositoryImpl implements CatalogReader {
  const CatalogRepositoryImpl(this._remote);
  final CatalogRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Product>>> getProducts(CatalogQuery query) =>
      guardCall<List<Product>>(() => _remote.getProducts(query));

  @override
  Future<Either<Failure, List<Store>>> getStores() =>
      guardCall<List<Store>>(_remote.getStores);
}
