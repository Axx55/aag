import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'category_model.dart';

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(Supabase.instance.client);
});

class CategoriesRepository {
  final SupabaseClient _client;

  CategoriesRepository(this._client);

  Future<List<Category>> getCategories() async {
    final List<dynamic> response = await _client.rpc('get_my_categories');
    return response.map((e) => Category.fromMap(e)).toList();
  }

  Future<void> addCategory(Category category) async {
    await _client.rpc(
      'create_category',
      params: {
        'p_name': category.name,
        'p_color': category.color,
        'p_icon': category.icon,
      },
    );
  }

  Future<void> updateCategory(Category category) async {
    await _client.rpc(
      'update_category',
      params: {
        'p_id': category.id,
        'p_name': category.name,
        'p_color': category.color,
        'p_icon': category.icon,
      },
    );
  }

  Future<void> deleteCategory(String id) async {
    await _client.rpc('delete_category', params: {'p_id': id});
  }
}
