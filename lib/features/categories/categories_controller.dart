import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'category_model.dart';
import 'categories_repository.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(categoriesRepositoryProvider);
  return repository.getCategories();
});

final categoriesControllerProvider =
    AsyncNotifierProvider<CategoriesController, void>(CategoriesController.new);

class CategoriesController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    return null;
  }

  Future<void> addCategory(Category category) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(categoriesRepositoryProvider);
      await repository.addCategory(category);
      ref.invalidate(categoriesProvider);
    });
  }

  Future<void> updateCategory(Category category) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(categoriesRepositoryProvider);
      await repository.updateCategory(category);
      ref.invalidate(categoriesProvider);
    });
  }

  Future<void> deleteCategory(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(categoriesRepositoryProvider);
      await repository.deleteCategory(id);
      ref.invalidate(categoriesProvider);
    });
  }
}
