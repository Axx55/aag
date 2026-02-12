import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'order_model.dart';
import 'orders_repository.dart';

final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final repository = ref.watch(ordersRepositoryProvider);
  return repository.getOrders();
});

final ordersControllerProvider = AsyncNotifierProvider<OrdersController, void>(
  OrdersController.new,
);

class OrdersController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    return null;
  }

  Future<void> updateStatus(String id, String status) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(ordersRepositoryProvider);
      await repository.updateOrderStatus(id, status);
      ref.invalidate(ordersProvider);
    });
  }
}
