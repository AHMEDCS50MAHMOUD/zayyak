import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/network/guard_call.dart';
import 'package:zayyak/features/reviews/data/datasources/reviews_remote_datasource.dart';
import 'package:zayyak/features/reviews/domain/entities/product_review.dart';
import 'package:zayyak/features/reviews/domain/entities/review_eligibility.dart';
import 'package:zayyak/features/reviews/domain/repositories/reviews_repository.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  const ReviewsRepositoryImpl(this._remote);
  final ReviewsRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<ProductReview>>> getProductReviews(
          String productId) =>
      guardCall<List<ProductReview>>(
          () => _remote.getProductReviews(productId));

  @override
  Future<Either<Failure, List<ReviewEligibility>>> getMyEligibility() =>
      guardCall<List<ReviewEligibility>>(_remote.getMyEligibility);

  @override
  Future<Either<Failure, String>> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    String? comment,
  }) =>
      guardCall(() => _remote.submitReview(
            productId: productId,
            orderId:   orderId,
            rating:    rating,
            comment:   comment,
          ));

  @override
  Future<Either<Failure, Unit>> setVisibility({
    required String reviewId,
    required bool visible,
  }) =>
      guardCall(() async {
        await _remote.setVisibility(reviewId: reviewId, visible: visible);
        return unit;
      });
}
