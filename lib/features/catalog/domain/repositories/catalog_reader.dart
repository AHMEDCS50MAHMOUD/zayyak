import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/stores/domain/entities/store.dart';

abstract interface class CatalogReader {
  Future<Either<Failure, List<Product>>> getProducts(CatalogQuery query);

  Future<Either<Failure, List<Store>>> getStores();
}
