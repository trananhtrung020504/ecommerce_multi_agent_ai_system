import 'package:laptrinhdidong/model/order/order_review_model.dart';

sealed class GetOrdersForReviewResponse {}

class GetOrdersForReviewSuccess extends GetOrdersForReviewResponse {
  final OrderForReviewModel orderForReview;

  GetOrdersForReviewSuccess({required this.orderForReview});
}

class GetOrdersForReviewFailed extends GetOrdersForReviewResponse {
  final String message;

  GetOrdersForReviewFailed({required this.message});
}

sealed class SubmitReviewResponse {}

class SubmitReviewSuccess extends SubmitReviewResponse {
  final String message;

  SubmitReviewSuccess({required this.message});
}

class SubmitReviewFailed extends SubmitReviewResponse {
  final String message;

  SubmitReviewFailed({required this.message});
}

sealed class CancelOrderResponse {}

class CancelOrderSuccess extends CancelOrderResponse {
  final String message;

  CancelOrderSuccess({required this.message});
}

class CancelOrderFailed extends CancelOrderResponse {
  final String message;

  CancelOrderFailed({required this.message});
}
