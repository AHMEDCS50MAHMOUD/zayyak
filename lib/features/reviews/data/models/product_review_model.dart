import 'package:zayyak/features/reviews/domain/entities/product_review.dart';

class ProductReviewModel extends ProductReview {
  const ProductReviewModel({
    required super.id,
    required super.productId,
    required super.customerId,
    required super.orderId,
    required super.rating,
    required super.isVisible,
    required super.createdAt,
    super.customerName,
    super.comment,
  });

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'];
    return ProductReviewModel(
      id:           json['id'] as String,
      productId:    json['product_id'] as String,
      customerId:   json['customer_id'] as String,
      orderId:      json['order_id'] as String,
      rating:       (json['rating'] as num).toInt(),
      comment:      json['comment'] as String?,
      isVisible:    json['is_visible'] as bool,
      createdAt:    DateTime.parse(json['created_at'] as String).toLocal(),
      customerName: profile is Map ? profile['full_name'] as String? : null,
    );
  }
}
