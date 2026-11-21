import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/error/failure_exception.dart';
import 'package:zayyak/core/providers/supabase_provider.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/reviews/data/datasources/reviews_remote_datasource.dart';
import 'package:zayyak/features/reviews/data/repositories/reviews_repository_impl.dart';
import 'package:zayyak/features/reviews/domain/entities/product_review.dart';
import 'package:zayyak/features/reviews/domain/entities/review_eligibility.dart';
import 'package:zayyak/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:zayyak/features/reviews/domain/usecases/get_my_eligibility.dart';
import 'package:zayyak/features/reviews/domain/usecases/get_product_reviews.dart';
import 'package:zayyak/features/reviews/domain/usecases/submit_review.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => ReviewsRepositoryImpl(
    ReviewsRemoteDataSourceImpl(ref.watch(supabaseClientProvider)),
  ),
);

final getProductReviewsUseCaseProvider = Provider<GetProductReviews>(
  (ref) => GetProductReviews(ref.watch(reviewsRepositoryProvider)),
);

final submitReviewUseCaseProvider = Provider<SubmitReview>(
  (ref) => SubmitReview(ref.watch(reviewsRepositoryProvider)),
);

final getMyEligibilityUseCaseProvider = Provider<GetMyEligibility>(
  (ref) => GetMyEligibility(ref.watch(reviewsRepositoryProvider)),
);

final productReviewsProvider =
    FutureProvider.autoDispose.family<List<ProductReview>, String>(
  (ref, productId) async {
    final result = await ref
        .watch(getProductReviewsUseCaseProvider)(productId);
    return result.getOrThrow();
  },
);

final myEligibilityProvider =
    FutureProvider.autoDispose<List<ReviewEligibility>>((ref) async {
  final result = await ref
      .watch(getMyEligibilityUseCaseProvider)(const NoParams());
  return result.getOrThrow();
});
