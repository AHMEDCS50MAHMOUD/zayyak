import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/features/reviews/domain/entities/product_review.dart';
import 'package:zayyak/features/reviews/domain/entities/review_eligibility.dart';

abstract interface class ReviewsRepository {
  Future<Either<Failure, List<ProductReview>>> getProductReviews(
      String productId);

  Future<Either<Failure, List<ReviewEligibility>>> getMyEligibility();

  Future<Either<Failure, String>> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    String? comment,
  });

  /// Admin only.
  Future<Either<Failure, Unit>> setVisibility({
    required String reviewId,
    required bool visible,
  });
}
