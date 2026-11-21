import 'package:equatable/equatable.dart';

/// Whether a customer can review a specific product.
class ReviewEligibility extends Equatable {
  const ReviewEligibility({
    required this.productId,
    required this.orderId,
    required this.canReview,
  });

  final String productId;
  final String orderId;
  final bool canReview;

  @override
  List<Object?> get props => [productId, orderId, canReview];
}
