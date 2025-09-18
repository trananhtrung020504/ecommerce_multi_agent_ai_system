

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Order/controller/order_controller.dart';
import 'package:laptrinhdidong/features/main/features/Order/typedef/order_response.dart';
import 'package:laptrinhdidong/model/order/order_model.dart';
class OrderStatusState {
  final List<OrderModel> orders;

  OrderStatusState({required this.orders});


  OrderStatusState copyWith({
    List<OrderModel>? orders
}){
    return OrderStatusState(orders: orders ?? this.orders);
  }
}

class OrderStatusNotifierController extends AsyncNotifier<OrderStatusState> {

  final String status;
  OrderStatusNotifierController(this.status);


  @override
  FutureOr<OrderStatusState> build() async {

    final result = await ref.read(OrderControllerProvider).getOrderByStatus(status: status);

    if(result is GetOrderByStatusSuccess){
      final orders = result.orders;

      return OrderStatusState(orders: orders);
    }

    return OrderStatusState(orders: []);
  }
}

final OrderStatusNotifierControllerProvider = AsyncNotifierProvider.family<OrderStatusNotifierController,OrderStatusState,String>(OrderStatusNotifierController.new);