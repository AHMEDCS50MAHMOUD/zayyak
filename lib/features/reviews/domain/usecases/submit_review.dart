import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:zayyak/core/error/failures.dart';
import 'package:zayyak/core/usecase/usecase.dart';
import 'package:zayyak/features/reviews/domain/repositories/reviews_repository.dart';

class SubmitReview implements UseCase<String, SubmitReviewParams> {
  const SubmitReview(this._repository);
  final ReviewsRepository _repository;

  @override
  Future<Either<Failure, String>> call(SubmitReviewParams params) =>
      _repository.submitReview(
        productId: params.productId,
        orderId:   params.orderId,
        rating:    params.rating,
        comment:   params.comment,
      );
}

class SubmitReviewParams extends Equatable {
  const SubmitReviewParams({
    required this.productId,
    required this.orderId,
    required this.rating,
    this.comment,
  });

  final String productId;
  final String orderId;
  final int rating;
  final String? comment;

  @override
  List<Object?> get props => [productId, orderId, rating, comment];
}
