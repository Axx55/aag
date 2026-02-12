import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'customer_model.dart';

final customersRepositoryProvider = Provider<CustomersRepository>((ref) {
  return CustomersRepository(Supabase.instance.client);
});

class CustomersRepository {
  final SupabaseClient _client;

  CustomersRepository(this._client);

  Future<List<Customer>> getCustomers() async {
    final List<dynamic> response = await _client.rpc('get_my_customers');
    return response.map((e) => Customer.fromJson(e)).toList();
  }

  Future<void> deleteCustomer(String id) async {
    await _client.rpc('delete_customer', params: {'p_id': id});
  }
}
