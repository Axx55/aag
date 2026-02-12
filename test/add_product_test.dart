import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
  test('Add product to Supabase', () async {
    const supabaseUrl = 'https://fdxsglrmjsdeabfzfxyn.supabase.co';
    const supabaseAnonKey =
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZkeHNnbHJtanNkZWFiZnpmeHluIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA3NDM2MjAsImV4cCI6MjA4NjMxOTYyMH0.2tjGdtHuNt30UVrb0qYJvnZZd_DCawd45O_CzlFN-3Y';

    final client = SupabaseClient(
      supabaseUrl,
      supabaseAnonKey,
      authOptions: AuthClientOptions(pkceAsyncStorage: LocalStorageMock()),
    );

    // Sign up/in a test user
    final email =
        'test_add_${DateTime.now().millisecondsSinceEpoch}@example.com';
    final password = 'password123';

    print('Signing up test user: $email');
    await client.auth.signUp(email: email, password: password);

    // Create product
    final productId = const Uuid().v4();
    final productData = {
      'id': productId,
      'name': 'Test Product Programmatic',
      'price': 99.99,
      'stock': 100,
      'image_url': 'https://via.placeholder.com/150',
      'created_at': DateTime.now().toIso8601String(),
    };

    print('Inserting product: $productId');
    await client.from('products').insert(productData);

    // Verify
    final response = await client
        .from('products')
        .select()
        .eq('id', productId)
        .single();
    expect(response['id'], productId);
    expect(response['name'], 'Test Product Programmatic');

    print('Product verified successfully!');
  });
}
