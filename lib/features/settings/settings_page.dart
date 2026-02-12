import 'package:flutter/material.dart';
import 'package:store_admin_flutter/core/ui/responsive_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'settings_controller.dart';
import 'settings_model.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _googleMapUrlController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _instagramController = TextEditingController();
  final _facebookController = TextEditingController();
  String? _selectedCurrencyCode;
  bool _isLoading = false;
  String? _settingsId;

  @override
  void initState() {
    super.initState();
    // Load initial data
    ref.read(settingsProvider.future).then((settings) {
      if (settings != null) {
        _settingsId = settings.id;
        _storeNameController.text = settings.storeName ?? '';
        _selectedCurrencyCode = settings.currencyCode;
        _descriptionController.text = settings.description ?? '';
        _googleMapUrlController.text = settings.googleMapUrl ?? '';
        _whatsappController.text = settings.whatsapp ?? '';
        _instagramController.text = settings.instagram ?? '';
        _facebookController.text = settings.facebook ?? '';
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _descriptionController.dispose();
    _googleMapUrlController.dispose();
    _whatsappController.dispose();
    _instagramController.dispose();
    _facebookController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate() || _settingsId == null) return;

    setState(() => _isLoading = true);

    final settings = StoreSettings(
      id: _settingsId!, // Use existing ID
      storeName: _storeNameController.text.trim(),
      currencyCode: _selectedCurrencyCode,
      description: _descriptionController.text.trim(),
      googleMapUrl: _googleMapUrlController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
      instagram: _instagramController.text.trim(),
      facebook: _facebookController.text.trim(),
      updatedAt: DateTime.now(),
    );

    try {
      await ref
          .read(settingsControllerProvider.notifier)
          .updateSettings(settings);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الإعدادات بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في حفظ الإعدادات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      prefixIcon: Icon(icon),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);
    final currenciesAsync = ref.watch(currenciesProvider);

    return ResponsivePage(
      builder: (context, params) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الإعدادات',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'تخصيص إعدادات المتجر العامة',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: settingsAsync.when(
                  data: (settings) {
                    return Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'معلومات المتجر',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Store Name
                            TextFormField(
                              controller: _storeNameController,
                              decoration: _buildInputDecoration(
                                'اسم المتجر',
                                LucideIcons.store,
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'مطلوب'
                                  : null,
                            ),
                            const SizedBox(height: 16),

                            // Currency Dropdown
                            currenciesAsync.when(
                              data: (currencies) =>
                                  DropdownButtonFormField<String>(
                                    value: _selectedCurrencyCode,
                                    decoration: _buildInputDecoration(
                                      'العملة',
                                      LucideIcons.banknote,
                                    ),
                                    items: currencies.map((currency) {
                                      return DropdownMenuItem(
                                        value: currency.code,
                                        child: Text(
                                          '${currency.name} (${currency.symbol})',
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) => setState(
                                      () => _selectedCurrencyCode = val,
                                    ),
                                    validator: (value) =>
                                        value == null ? 'مطلوب' : null,
                                  ),
                              loading: () => const LinearProgressIndicator(),
                              error: (err, _) => Center(
                                child: Text('خطأ في تحميل العملات: $err'),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Description
                            TextFormField(
                              controller: _descriptionController,
                              decoration: _buildInputDecoration(
                                'وصف المتجر',
                                LucideIcons.fileText,
                              ),
                              maxLines: 3,
                            ),
                            const SizedBox(height: 32),

                            const Text(
                              'وسائل التواصل والموقع',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Google Maps
                            TextFormField(
                              controller: _googleMapUrlController,
                              decoration: _buildInputDecoration(
                                'رابط الموقع (Google Maps)',
                                LucideIcons.mapPin,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // WhatsApp
                            TextFormField(
                              controller: _whatsappController,
                              decoration: _buildInputDecoration(
                                'رابط واتساب',
                                LucideIcons.messageCircle,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Instagram
                            TextFormField(
                              controller: _instagramController,
                              decoration: _buildInputDecoration(
                                'رابط انستجرام',
                                LucideIcons.instagram,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Facebook
                            TextFormField(
                              controller: _facebookController,
                              decoration: _buildInputDecoration(
                                'رابط فيسبوك',
                                LucideIcons.facebook,
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Save Button
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _isLoading ? null : _saveSettings,
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(LucideIcons.save),
                                label: const Text('حفظ التغييرات'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFC5A059),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('حدث خطأ: $err')),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
