import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/catalog/domain/entities/catalog_query.dart';
import 'package:zayyak/features/catalog/domain/repositories/catalog_reader.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';

class GetCatalogProducts implements UseCase<List<Product>, CatalogQuery> {
  const GetCatalogProducts(this._reader);
  final CatalogReader _reader;

  @override
  Future<Either<Failure, List<Product>>> call(CatalogQuery query) =>
      _reader.getProducts(query);
}
