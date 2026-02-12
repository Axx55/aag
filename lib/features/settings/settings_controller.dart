import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_model.dart';
import 'settings_repository.dart';

final settingsProvider = FutureProvider<StoreSettings?>((ref) async {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.getSettings();
});

final currenciesProvider = FutureProvider<List<Currency>>((ref) async {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.getCurrencies();
});

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, void>(SettingsController.new);

class SettingsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    return null;
  }

  Future<void> updateSettings(StoreSettings settings) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(settingsRepositoryProvider);
      await repository.updateSettings(settings);
      ref.invalidate(settingsProvider);
    });
  }
}
