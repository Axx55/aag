import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:store_admin_flutter/core/supabase_config.dart';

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
  test('Tenant isolation test - Different users see different data', () async {
    // Create two separate clients for two different users
    final client1 = SupabaseClient(
      SupabaseConfig.url,
      SupabaseConfig.anonKey,
      authOptions: AuthClientOptions(pkceAsyncStorage: LocalStorageMock()),
    );

    final client2 = SupabaseClient(
      SupabaseConfig.url,
      SupabaseConfig.anonKey,
      authOptions: AuthClientOptions(pkceAsyncStorage: LocalStorageMock()),
    );

    // User 1: Sign up
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final user1Email = 'user1_$timestamp@example.com';
    final user1Password = 'password123';

    final authResponse1 = await client1.auth.signUp(
      email: user1Email,
      password: user1Password,
    );
    final user1Id = authResponse1.user!.id;
    print('User 1 created: $user1Id');

    // Create store and profile for user 1 manually (since trigger may not work)
    final store1 = await client1
        .from('store_settings')
        .insert({'store_name': 'متجر المستخدم الأول', 'currency_code': 'SAR'})
        .select()
        .single();

    await client1.from('profiles').insert({
      'id': user1Id,
      'store_id': store1['id'],
      'role': 'admin',
    });

    // User 1: Add a category
    final category1Id = await client1
        .from('categories')
        .insert({'name': 'User1 Category', 'store_id': store1['id']})
        .select('id')
        .single();
    print('User 1 created category: ${category1Id['id']}');

    // User 2: Sign up
    final user2Email = 'user2_$timestamp@example.com';
    final user2Password = 'password456';

    final authResponse2 = await client2.auth.signUp(
      email: user2Email,
      password: user2Password,
    );
    final user2Id = authResponse2.user!.id;
    print('User 2 created: $user2Id');

    // Create store and profile for user 2
    final store2 = await client2
        .from('store_settings')
        .insert({'store_name': 'متجر المستخدم الثاني', 'currency_code': 'USD'})
        .select()
        .single();

    await client2.from('profiles').insert({
      'id': user2Id,
      'store_id': store2['id'],
      'role': 'admin',
    });

    // User 2: Add a different category
    final category2Id = await client2
        .from('categories')
        .insert({'name': 'User2 Category', 'store_id': store2['id']})
        .select('id')
        .single();
    print('User 2 created category: ${category2Id['id']}');

    // VERIFICATION: User 1 should only see their own category
    final user1Categories = await client1
        .from('categories')
        .select()
        .eq('store_id', store1['id']);
    print('User 1 sees ${user1Categories.length} categories');
    expect(user1Categories.length, 1);
    expect(user1Categories[0]['name'], 'User1 Category');

    // VERIFICATION: User 2 should only see their own category
    final user2Categories = await client2
        .from('categories')
        .select()
        .eq('store_id', store2['id']);
    print('User 2 sees ${user2Categories.length} categories');
    expect(user2Categories.length, 1);
    expect(user2Categories[0]['name'], 'User2 Category');

    // VERIFICATION: With RLS, User 1 should NOT be able to see User 2's data
    final user1AllCategories = await client1.from('categories').select();
    print(
      'User 1 sees ${user1AllCategories.length} total categories (with RLS)',
    );
    // Should only see their own if RLS is working
    expect(
      user1AllCategories.every((cat) => cat['store_id'] == store1['id']),
      true,
    );

    print('✅ Tenant Isolation Verified!');
  });
}
