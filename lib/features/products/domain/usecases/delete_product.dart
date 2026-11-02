import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/products/domain/repositories/product_writer.dart';

/// Param = the product id.
class DeleteProduct implements UseCase<Unit, String> {
  const DeleteProduct(this._writer);
  final ProductWriter _writer;

  @override
  Future<Either<Failure, Unit>> call(String productId) =>
      _writer.deleteProduct(productId);
}
