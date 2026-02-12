import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'products_controller.dart';
import 'product_model.dart';
import 'products_repository.dart';
import '../categories/categories_controller.dart';

class ProductAddEditPage extends ConsumerStatefulWidget {
  final String? productId;
  const ProductAddEditPage({super.key, this.productId});

  @override
  ConsumerState<ProductAddEditPage> createState() => _ProductAddEditPageState();
}

class _ProductAddEditPageState extends ConsumerState<ProductAddEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _skuController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageController = TextEditingController();
  String? _selectedCategoryId;
  bool _isLoading = false;
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      if (widget.productId != null) {
        _loadProduct();
      }
      _isInit = false;
    }
  }

  Future<void> _loadProduct() async {
    setState(() => _isLoading = true);
    try {
      final repository = ref.read(productsRepositoryProvider);
      final product = await repository.getProduct(widget.productId!);

      _nameController.text = product.name;
      _priceController.text = product.price?.toString() ?? '';
      _stockController.text = product.stock.toString();
      _skuController.text = product.sku ?? '';
      _descriptionController.text = product.description ?? '';
      _imageController.text = product.imageUrl ?? '';
      _selectedCategoryId = product.categoryId;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل المنتج: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _skuController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() => _isLoading = true);
      try {
        final bytes = await image.readAsBytes();
        final fileExt = image.name.split('.').last;
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
        final filePath = fileName;

        await Supabase.instance.client.storage
            .from('products')
            .uploadBinary(
              filePath,
              bytes,
              fileOptions: FileOptions(contentType: 'image/$fileExt'),
            );

        final imageUrl = Supabase.instance.client.storage
            .from('products')
            .getPublicUrl(filePath);

        setState(() {
          _imageController.text = imageUrl;
          _isLoading = false;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطأ في رفع الصورة: $e'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final product = Product(
      id: widget.productId ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      categoryId: _selectedCategoryId,
      price: double.tryParse(_priceController.text.trim()),
      stock: int.tryParse(_stockController.text.trim()) ?? 0,
      sku: _skuController.text.trim().isEmpty
          ? null
          : _skuController.text.trim(),
      imageUrl: _imageController.text.trim().isEmpty
          ? null
          : _imageController.text.trim(),
      createdAt: DateTime.now(),
    );

    try {
      if (widget.productId != null) {
        await ref
            .read(productsControllerProvider.notifier)
            .updateProduct(product);
      } else {
        await ref.read(productsControllerProvider.notifier).addProduct(product);
      }

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.productId != null
                  ? 'تم تحديث المنتج بنجاح'
                  : 'تم إضافة المنتج بنجاح',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في حفظ المنتج: $e'),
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
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      prefixIcon: Icon(icon, color: Colors.grey.shade600),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.productId != null ? 'تعديل المنتج' : 'إضافة منتج جديد',
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      backgroundColor: const Color(0xFFF9FAFB),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child:
                _isLoading &&
                    _isInit // Show loading only on initial load if fetching
                ? const Center(child: CircularProgressIndicator())
                : Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.productId != null
                              ? 'تعديل بيانات المنتج'
                              : 'معلومات المنتج',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Name
                        TextFormField(
                          controller: _nameController,
                          decoration: _buildInputDecoration(
                            'اسم المنتج *',
                            LucideIcons.package,
                          ),
                          validator: (value) =>
                              value == null || value.isEmpty ? 'مطلوب' : null,
                        ),
                        const SizedBox(height: 24),

                        // Category & Price
                        Row(
                          children: [
                            Expanded(
                              child: categoriesAsync.maybeWhen(
                                data: (categories) =>
                                    DropdownButtonFormField<String>(
                                      value: _selectedCategoryId,
                                      decoration: _buildInputDecoration(
                                        'التصنيف',
                                        LucideIcons.tag,
                                      ),
                                      items: categories.map((cat) {
                                        return DropdownMenuItem(
                                          value: cat.id,
                                          child: Text(
                                            '${cat.icon ?? "📁"} ${cat.name}',
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) => setState(
                                        () => _selectedCategoryId = val,
                                      ),
                                    ),
                                orElse: () => const Center(
                                  child: LinearProgressIndicator(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: TextFormField(
                                controller: _priceController,
                                decoration: _buildInputDecoration(
                                  'السعر *',
                                  Icons.attach_money,
                                ).copyWith(suffixText: 'ر.س'),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d*'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Stock & SKU
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _stockController,
                                decoration: _buildInputDecoration(
                                  'الكمية في المخزون',
                                  LucideIcons.boxes,
                                ),
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: TextFormField(
                                controller: _skuController,
                                decoration: _buildInputDecoration(
                                  'رقم المرجع (SKU)',
                                  LucideIcons.scanLine,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          decoration: _buildInputDecoration(
                            'وصف المنتج',
                            LucideIcons.fileText,
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 24),

                        // Image Upload
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: 200,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.grey.shade300,
                                style: BorderStyle.solid,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.grey.shade50,
                            ),
                            child: _imageController.text.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.network(
                                          _imageController.text,
                                          fit: BoxFit.cover,
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: IconButton(
                                            icon: const Icon(
                                              Icons.close,
                                              color: Colors.red,
                                            ),
                                            onPressed: () => setState(
                                              () => _imageController.clear(),
                                            ),
                                            style: IconButton.styleFrom(
                                              backgroundColor: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        LucideIcons.imagePlus,
                                        size: 48,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'اضغط لرفع صورة المنتج',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Actions
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => context.pop(),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 20,
                                ),
                                side: BorderSide(color: Colors.grey.shade300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'إلغاء',
                                style: TextStyle(color: Colors.black87),
                              ),
                            ),
                            const SizedBox(width: 16),
                            FilledButton(
                              onPressed: _isLoading ? null : _saveProduct,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFC5A059),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 48,
                                  vertical: 20,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      widget.productId != null
                                          ? 'حفظ التعديلات'
                                          : 'حفظ المنتج',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
