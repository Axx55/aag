import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:store_admin_flutter/core/supabase_config.dart';
import 'package:store_admin_flutter/features/settings/settings_model.dart';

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
  test('Currency integration test', () async {
    final client = SupabaseClient(
      SupabaseConfig.url,
      SupabaseConfig.anonKey,
      authOptions: AuthClientOptions(pkceAsyncStorage: LocalStorageMock()),
    );

    // Sign in
    final email =
        'test_currency_${DateTime.now().millisecondsSinceEpoch}@example.com';
    final password = 'password123';
    await client.auth.signUp(email: email, password: password);

    // Get settings ID
    final existingParams = await client
        .from('store_settings')
        .select()
        .limit(1)
        .maybeSingle();
    final String settingsId =
        existingParams?['id'] ?? 'b7712b5a-7e17-49b1-89f4-6ce97b49694d';

    // Update settings with a currency code
    await client
        .from('store_settings')
        .update({
          'currency_code': 'USD',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', settingsId);

    // Fetch settings with join
    final response = await client
        .from('store_settings')
        .select('*, currencies(symbol)')
        .eq('id', settingsId)
        .single();

    print('Response: $response');

    final settings = StoreSettings.fromJson(response);

    expect(settings.currencyCode, 'USD');
    expect(settings.currencySymbol, '\$');

    // Test another currency
    await client
        .from('store_settings')
        .update({'currency_code': 'SAR'})
        .eq('id', settingsId);

    final response2 = await client
        .from('store_settings')
        .select('*, currencies(symbol)')
        .eq('id', settingsId)
        .single();

    final settings2 = StoreSettings.fromJson(response2);
    expect(settings2.currencyCode, 'SAR');
    expect(settings2.currencySymbol, 'ر.س');

    print('Currency integration verified!');
  });
}
