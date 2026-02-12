import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:store_admin_flutter/core/supabase_config.dart';
import 'package:uuid/uuid.dart';

class LocalStorageMock extends GotrueAsyncStorage {
  final Map<String, String> _storage = {};

  @override
  Future<String?> getItem({required String key}) async {
    return _storage[key];
  }

  @override
  Future<void> setItem({required String key, required String value}) async {
    _storage[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _storage.remove(key);
  }
}

void main() {
  test('Tenant currency sync test', () async {
    final client = SupabaseClient(
      SupabaseConfig.url,
      SupabaseConfig.anonKey,
      authOptions: AuthClientOptions(pkceAsyncStorage: LocalStorageMock()),
    );

    // 1. Sign in/up
    final email =
        'test_tenant_${DateTime.now().millisecondsSinceEpoch}@example.com';
    final password = 'password123';
    await client.auth.signUp(email: email, password: password);

    // 2. Get existing store (default)
    final existingStore = await client
        .from('store_settings')
        .select()
        .limit(1)
        .maybeSingle();
    if (existingStore == null) {
      fail('No store_settings found');
    }
    final String storeId = existingStore['id'];

    // Ensure default currency is USD
    await client
        .from('store_settings')
        .update({'currency_code': 'USD'})
        .eq('id', storeId);

    // 3. Create a product linked to this store (without explicit currency)
    final productId = const Uuid().v4();
    final productData = {
      'id': productId,
      'name': 'Test Tenant Product',
      'price': 100,
      'stock': 10,
      'store_id': storeId,
      // 'currency_code' is OMITTED, should be set by trigger
    };
    await client.from('products').insert(productData);

    // 4. Verify product has USD
    var product = await client
        .from('products')
        .select()
        .eq('id', productId)
        .single();
    expect(product['currency_code'], 'USD');
    expect(product['store_id'], storeId);
    print('Initial insert verified: Currency is USD');

    // 5. Update store currency to SAR
    print('Updating store currency to SAR...');
    await client
        .from('store_settings')
        .update({'currency_code': 'SAR'})
        .eq('id', storeId);

    // 6. Verify product currency updated to SAR (Trigger check)
    product = await client
        .from('products')
        .select()
        .eq('id', productId)
        .single();
    expect(product['currency_code'], 'SAR');
    print('Trigger verified: Currency updated to SAR');

    // Clean up (optional, or rely on test DB reset)
  });
}
