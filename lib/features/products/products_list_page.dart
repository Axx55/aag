import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'product_model.dart';
import 'products_controller.dart';
import 'package:store_admin_flutter/features/settings/settings_controller.dart';

import 'package:store_admin_flutter/core/ui/responsive_page.dart';

class ProductsListPage extends ConsumerWidget {
  const ProductsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final settingsAsync = ref.watch(settingsProvider);
    final currencySymbol = settingsAsync.value?.currencySymbol ?? 'ر.ي';

    // Listen for controller errors
    ref.listen<AsyncValue<void>>(productsControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (error, stack) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('حدث خطأ: ${error.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        },
      );
    });

    return ResponsivePage(
      builder: (context, params) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Responsive Header
            _buildHeader(context, params),
            const SizedBox(height: 24),

            // Responsive Grid
            Expanded(
              child: productsAsync.when(
                data: (products) {
                  if (products.isEmpty) {
                    return const Center(child: Text('لا توجد منتجات حتى الآن'));
                  }
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: params.isMobile
                          ? 200
                          : 300, // Smaller cards on mobile
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _ProductCard(
                        product: product,
                        currencySymbol: currencySymbol,
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('حدث خطأ: $err')),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, ResponsiveParams params) {
    // Mobile: Column layout
    if (params.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'قائمة المنتجات',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text(
            'إدارة جميع المنتجات المتاحة في المتجر',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.go('/products/new'),
            icon: const Icon(Icons.add),
            label: const Text('إضافة منتج جديد'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC5A059),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      );
    }

    // Desktop/Tablet: Row layout
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'قائمة المنتجات',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                'إدارة جميع المنتجات المتاحة في المتجر',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
        FilledButton.icon(
          onPressed: () => context.go('/products/new'),
          icon: const Icon(Icons.add),
          label: const Text('إضافة منتج جديد'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFC5A059),
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final String currencySymbol;

  const _ProductCard({required this.product, required this.currencySymbol});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                    Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(
                          LucideIcons.imageOff,
                          size: 48,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  else
                    Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        LucideIcons.image,
                        size: 48,
                        color: Colors.grey,
                      ),
                    ),
                  // Price Tag
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${product.price ?? 0} $currencySymbol',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Details
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.description ?? 'لا يوجد وصف',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Stock Status
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: product.stock > 0
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            product.stock > 0
                                ? 'متوفر (${product.stock})'
                                : 'نفذت الكمية',
                            style: TextStyle(
                              color: product.stock > 0
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Actions
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(LucideIcons.edit, size: 16),
                              onPressed: () {
                                // TODO: Navigate to edit
                                context.push('/products/edit/${product.id}');
                              },
                              tooltip: 'تعديل',
                            ),
                            Consumer(
                              builder: (context, ref, _) {
                                return IconButton(
                                  icon: const Icon(
                                    LucideIcons.trash2,
                                    size: 16,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    // Confirm delete
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('حذف المنتج'),
                                        content: const Text(
                                          'هل أنت متأكد من حذف هذا المنتج؟',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text('إلغاء'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    productsControllerProvider
                                                        .notifier,
                                                  )
                                                  .deleteProduct(product.id);
                                              Navigator.pop(context);
                                            },
                                            child: const Text(
                                              'حذف',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  tooltip: 'حذف',
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
