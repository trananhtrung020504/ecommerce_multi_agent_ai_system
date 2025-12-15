import 'package:laptrinhdidong/model/order/order_model.dart';

sealed class GetOrderReviewResponse {}

class GetOrderReviewSuccess extends GetOrderReviewResponse{
  final List<OrderReviewModel> orders;

  GetOrderReviewSuccess({required this.orders});
}

class GetOrderReviewFailed extends GetOrderReviewResponse{
  final String message;

  GetOrderReviewFailed({required this.message});
}