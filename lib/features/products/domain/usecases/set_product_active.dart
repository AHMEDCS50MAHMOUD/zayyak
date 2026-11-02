import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/products/domain/repositories/product_writer.dart';

class SetProductActive implements UseCase<Unit, SetProductActiveParams> {
  const SetProductActive(this._writer);
  final ProductWriter _writer;

  @override
  Future<Either<Failure, Unit>> call(SetProductActiveParams params) =>
      _writer.setProductActive(
        productId: params.productId,
        isActive: params.isActive,
      );
}

class SetProductActiveParams extends Equatable {
  const SetProductActiveParams({
    required this.productId,
    required this.isActive,
  });

  final String productId;
  final bool isActive;

  @override
  List<Object?> get props => [productId, isActive];
}
