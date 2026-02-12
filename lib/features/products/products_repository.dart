import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'product_model.dart';

final productsRepositoryProvider = Provider((ref) {
  return ProductsRepository();
});

class ProductsRepository {
  final _client = Supabase.instance.client;

  Future<List<Product>> getProducts() async {
    final List<dynamic> response = await _client.rpc('get_my_products');
    return response.map((e) => Product.fromJson(e)).toList();
  }

  Future<Product> getProduct(String id) async {
    final List<dynamic> response = await _client.rpc(
      'get_product',
      params: {'p_id': id},
    );
    if (response.isEmpty) {
      throw Exception('Product not found');
    }
    return Product.fromJson(response.first);
  }

  Future<void> addProduct(Product product) async {
    await _client.rpc(
      'create_product',
      params: {
        'p_name': product.name,
        'p_price': product.price,
        'p_stock': product.stock,
        'p_category_id': product.categoryId,
        'p_image_url': product.imageUrl,
        'p_description': product.description,
        'p_sku': product.sku,
        'p_status': product.status,
      },
    );
  }

  Future<void> updateProduct(String id, Map<String, dynamic> updates) async {
    // We need to map the updates map to the RPC parameters
    // This is a bit tricky if checks are needed, but for now assuming full update or mapping available fields
    // The Controller passes `product.toJson()` which matches table columns, not RPC params exactly.
    // RPC expects: p_id, p_name, etc.
    // We should probably change the signature of updateProduct to take a Product object or map it here.

    // Let's rely on the keys from toJson() but maps them to p_...
    // But toJson keys are 'name', 'price'. RPC params are 'p_name', 'p_price'.

    final params = <String, dynamic>{'p_id': id};
    updates.forEach((key, value) {
      params['p_$key'] = value;
    });

    // Ensure all required params for RPC are present if it's a full update
    // But wait, the RPC update_product takes ALL arguments. It's a full update.
    // The previous code used .update(updates) which is partial.
    // My RPC `update_product` updates ALL fields.
    // I need to fetch existing product or ensure the caller provides all fields.
    // The `ProductsController` calls `updateProduct(product.id, product.toJson())`.
    // `product.toJson()` contains all fields.

    await _client.rpc('update_product', params: params);
  }

  Future<void> deleteProduct(String id) async {
    await _client.rpc('delete_product', params: {'p_id': id});
  }
}
