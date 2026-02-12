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
  test('Update store settings in Supabase', () async {
    final client = SupabaseClient(
      SupabaseConfig.url,
      SupabaseConfig.anonKey,
      authOptions: AuthClientOptions(pkceAsyncStorage: LocalStorageMock()),
    );

    // Sign up/in a test user
    final email =
        'test_settings_${DateTime.now().millisecondsSinceEpoch}@example.com';
    final password = 'password123';

    print('Signing up test user: $email');
    await client.auth.signUp(email: email, password: password);

    // Get existing settings
    final existingParams = await client
        .from('store_settings')
        .select()
        .limit(1)
        .maybeSingle();
    final String settingsId =
        existingParams?['id'] ??
        'b7712b5a-7e17-49b1-89f4-6ce97b49694d'; // Fallback to known ID if fetch unexpected

    print('Updating settings for ID: $settingsId');

    final updateData = {
      'google_map_url': 'https://maps.google.com/?q=TestLocation',
      'whatsapp': 'https://wa.me/966555555555',
      'instagram': 'https://instagram.com/teststore',
      'facebook': 'https://facebook.com/teststore',
      'updated_at': DateTime.now().toIso8601String(),
    };

    await client.from('store_settings').update(updateData).eq('id', settingsId);

    // Verify
    final updatedSettings = await client
        .from('store_settings')
        .select()
        .eq('id', settingsId)
        .single();

    expect(
      updatedSettings['google_map_url'],
      'https://maps.google.com/?q=TestLocation',
    );
    expect(updatedSettings['whatsapp'], 'https://wa.me/966555555555');
    expect(updatedSettings['instagram'], 'https://instagram.com/teststore');
    expect(updatedSettings['facebook'], 'https://facebook.com/teststore');

    print('Settings updated and verified successfully!');
  });
}
