import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/products/domain/entities/product_draft.dart';
import 'package:zayyak/features/products/domain/repositories/product_writer.dart';

class SaveProduct implements UseCase<String, ProductDraft> {
  const SaveProduct(this._writer);
  final ProductWriter _writer;

  @override
  Future<Either<Failure, String>> call(ProductDraft draft) =>
      _writer.saveProduct(draft);
}
