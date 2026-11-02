import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/products/domain/entities/product_draft.dart';

abstract interface class ProductWriter {
  /// Creates or updates a product and returns its id.
  Future<Either<Failure, String>> saveProduct(ProductDraft draft);

  Future<Either<Failure, Unit>> deleteProduct(String productId);

  Future<Either<Failure, Unit>> setProductActive({
    required String productId,
    required bool isActive,
  });
}
