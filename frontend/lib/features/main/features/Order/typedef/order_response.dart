import 'package:laptrinhdidong/model/order/order_model.dart';
import 'package:laptrinhdidong/model/shipping/shipping_model.dart';


sealed class GetOrderByStatusResponse{}

class GetOrderByStatusSuccess extends GetOrderByStatusResponse{
  final List<OrderModel> orders;

  GetOrderByStatusSuccess({required this.orders});
}

class GetOrderByStatusFailed extends GetOrderByStatusResponse {
  final String message;

  GetOrderByStatusFailed({required this.message});
}

sealed class CreateOrderResponse {}

class CreateOrderSuccess extends CreateOrderResponse{
  final String message;

  CreateOrderSuccess({required this.message});
}

class CreateOrderFailed extends CreateOrderResponse{
  final String message;

  CreateOrderFailed({required this.message});
}




sealed class GetShippingMethodReponse{}

class GetShippingMethodSuccess extends GetShippingMethodReponse{
  final List<ShippingModel> shipMethods;

  GetShippingMethodSuccess({required this.shipMethods});
}

class GetShippingMethodFailed extends GetShippingMethodReponse{
  final String message;

  GetShippingMethodFailed({required this.message});
}

