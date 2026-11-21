import 'package:equatable/equatable.dart';

class ProductReview extends Equatable {
  const ProductReview({
    required this.id,
    required this.productId,
    required this.customerId,
    required this.orderId,
    required this.rating,
    required this.isVisible,
    required this.createdAt,
    this.customerName,
    this.comment,
  });

  final String id;
  final String productId;
  final String customerId;
  final String orderId;
  final int rating;
  final String? comment;
  final String? customerName;
  final bool isVisible;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id, productId, customerId, orderId,
        rating, comment, isVisible, createdAt,
      ];
}
