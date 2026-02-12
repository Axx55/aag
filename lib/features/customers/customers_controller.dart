import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'customer_model.dart';
import 'customers_repository.dart';

final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final repository = ref.watch(customersRepositoryProvider);
  return repository.getCustomers();
});

final customersControllerProvider =
    AsyncNotifierProvider<CustomersController, void>(CustomersController.new);

class CustomersController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    return null;
  }

  Future<void> deleteCustomer(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(customersRepositoryProvider);
      await repository.deleteCustomer(id);
      ref.invalidate(customersProvider);
    });
  }
}
