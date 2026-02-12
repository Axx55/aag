import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'order_model.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository(Supabase.instance.client);
});

class OrdersRepository {
  final SupabaseClient _client;

  OrdersRepository(this._client);

  Future<List<Order>> getOrders() async {
    final List<dynamic> response = await _client.rpc('get_my_orders');
    return response.map((e) => Order.fromJson(e)).toList();
  }

  Future<void> updateOrderStatus(String id, String status) async {
    await _client.rpc(
      'update_order_status',
      params: {'p_id': id, 'p_status': status},
    );
  }
}
