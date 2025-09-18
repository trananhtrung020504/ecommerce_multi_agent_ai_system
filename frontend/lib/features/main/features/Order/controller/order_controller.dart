

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Order/repository/order_repository.dart';
import 'package:laptrinhdidong/features/main/features/Order/typedef/order_response.dart';
import 'package:laptrinhdidong/model/order/order_model.dart';

final OrderControllerProvider = Provider((ref) {
  final repo = ref.read(OrderRepositoryProvider);
  return OrderController(repo: repo);
});

final GetShippingMethodFutureProvider = FutureProvider((ref){
  final controller = ref.read(OrderControllerProvider);
  return controller.getShippingMethodController();
});

class OrderController {
  final OrderRepository repo;

  OrderController({ required this.repo});


  Future<CreateOrderResponse> createOrderResponse ({required String shippingId, String? voucher, required List<Map<String,dynamic>> orderItems}) async {
    return repo.createOrderRepository(shippingId: shippingId, voucher: voucher, orderItems: orderItems);
  }

  Future<GetShippingMethodReponse> getShippingMethodController() {
    return repo.getShippingMethodRepository();
  }

  Future<GetOrderByStatusResponse> getOrderByStatus({required String status}){
    return repo.getOrderByStatus(status: status);
  }
}