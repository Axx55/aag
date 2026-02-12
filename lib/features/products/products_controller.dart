import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'product_model.dart';
import 'products_repository.dart';

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repository = ref.watch(productsRepositoryProvider);
  return repository.getProducts();
});

final productsControllerProvider =
    AsyncNotifierProvider<ProductsController, void>(ProductsController.new);

class ProductsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    return null;
  }

  Future<void> addProduct(Product product) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(productsRepositoryProvider);
      await repository.addProduct(product);
      ref.invalidate(productsProvider);
    });
  }

  Future<void> updateProduct(Product product) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(productsRepositoryProvider);
      await repository.updateProduct(product.id, product.toJson());
      ref.invalidate(productsProvider);
    });
  }

  Future<void> deleteProduct(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(productsRepositoryProvider);
      await repository.deleteProduct(id);
      ref.invalidate(productsProvider);
    });
  }
}
