import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/products/domain/entities/product_category.dart';
import 'package:zayyak/features/products/domain/repositories/product_reader.dart';

class GetCategories implements UseCase<List<ProductCategory>, NoParams> {
  const GetCategories(this._reader);
  final ProductReader _reader;

  @override
  Future<Either<Failure, List<ProductCategory>>> call(NoParams params) =>
      _reader.getCategories();
}
