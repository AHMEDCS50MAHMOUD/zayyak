import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/reviews/domain/entities/product_review.dart';
import 'package:zayyak/features/reviews/domain/repositories/reviews_repository.dart';

class GetProductReviews implements UseCase<List<ProductReview>, String> {
  const GetProductReviews(this._repository);
  final ReviewsRepository _repository;

  @override
  Future<Either<Failure, List<ProductReview>>> call(String productId) =>
      _repository.getProductReviews(productId);
}
