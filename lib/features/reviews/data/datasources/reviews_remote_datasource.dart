import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zayyak/features/reviews/data/models/product_review_model.dart';
import 'package:zayyak/features/reviews/data/models/review_eligibility_model.dart';

abstract interface class ReviewsRemoteDataSource {
  Future<List<ProductReviewModel>> getProductReviews(String productId);
  Future<List<ReviewEligibilityModel>> getMyEligibility();
  Future<String> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    String? comment,
  });
  Future<void> setVisibility({required String reviewId, required bool visible});
}

class ReviewsRemoteDataSourceImpl implements ReviewsRemoteDataSource {
  const ReviewsRemoteDataSourceImpl(this._client);
  final SupabaseClient _client;

  @override
  Future<List<ProductReviewModel>> getProductReviews(String productId) async {
    final rows = await _client
        .from('product_reviews')
        .select('*, profiles(full_name)')
        .eq('product_id', productId)
        .eq('is_visible', true)
        .order('created_at', ascending: false);
    return rows.map(ProductReviewModel.fromJson).toList();
  }

  @override
  Future<List<ReviewEligibilityModel>> getMyEligibility() async {
    final rows = await _client
        .from('can_review_products')
        .select();
    return rows.map(ReviewEligibilityModel.fromJson).toList();
  }

  @override
  Future<String> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    String? comment,
  }) async {
    final id = await _client.rpc<dynamic>(
      'submit_review',
      params: {
        'p_product':  productId,
        'p_order':    orderId,
        'p_rating':   rating,
        'p_comment':  comment,
      },
    );
    return id as String;
  }

  @override
  Future<void> setVisibility({
    required String reviewId,
    required bool visible,
  }) async {
    await _client.rpc<dynamic>(
      'set_review_visibility',
      params: {'p_review': reviewId, 'p_visible': visible},
    );
  }
}
