import 'package:zayyak/features/reviews/domain/entities/review_eligibility.dart';

class ReviewEligibilityModel extends ReviewEligibility {
  const ReviewEligibilityModel({
    required super.productId,
    required super.orderId,
    required super.canReview,
  });

  factory ReviewEligibilityModel.fromJson(Map<String, dynamic> json) {
    return ReviewEligibilityModel(
      productId: json['product_id'] as String,
      orderId:   json['order_id'] as String,
      canReview: json['can_review'] as bool,
    );
  }
}
