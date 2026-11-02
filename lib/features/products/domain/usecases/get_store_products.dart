import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/repositories/product_reader.dart';

/// Param = the store id.
class GetStoreProducts implements UseCase<List<Product>, String> {
  const GetStoreProducts(this._reader);
  final ProductReader _reader;

  @override
  Future<Either<Failure, List<Product>>> call(String storeId) =>
      _reader.getStoreProducts(storeId);
}
