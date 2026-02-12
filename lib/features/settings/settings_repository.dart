import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'settings_model.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(Supabase.instance.client);
});

class SettingsRepository {
  final SupabaseClient _client;

  SettingsRepository(this._client);

  Future<StoreSettings?> getSettings() async {
    final List<dynamic> response = await _client.rpc('get_my_settings');
    if (response.isEmpty) return null;
    return StoreSettings.fromJson(response.first);
  }

  Future<List<Currency>> getCurrencies() async {
    final List<dynamic> response = await _client.rpc('get_currencies');
    return response.map((e) => Currency.fromJson(e)).toList();
  }

  Future<void> updateSettings(StoreSettings settings) async {
    await _client.rpc(
      'update_store_settings',
      params: {
        'p_store_name': settings.storeName,
        'p_currency_code': settings.currencyCode,
      },
    );
  }
}
