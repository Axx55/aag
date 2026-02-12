import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'orders_controller.dart';
import 'package:store_admin_flutter/core/ui/responsive_page.dart';

class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return ResponsivePage(
      builder: (context, params) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الطلبات',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'متابعة وتحديث حالة الطلبات',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: ordersAsync.when(
                  data: (orders) {
                    if (orders.isEmpty) {
                      return const Center(
                        child: Text('لا توجد طلبات حتى الآن'),
                      );
                    }
                    return DataTable2(
                      columns: const [
                        DataColumn(label: Text('رقم الطلب')),
                        DataColumn(label: Text('تاريخ الطلب')),
                        DataColumn(label: Text('المبلغ الإجمالي')),
                        DataColumn(label: Text('الحالة')),
                        DataColumn(label: Text('إجراءات')),
                      ],
                      rows: orders.map((order) {
                        return DataRow(
                          cells: [
                            DataCell(Text('#${order.id.substring(0, 8)}')),
                            DataCell(
                              Text(order.createdAt.toString().split(' ')[0]),
                            ),
                            DataCell(Text('${order.totalAmount} ر.س')),
                            DataCell(_buildStatusBadge(order.status)),
                            DataCell(
                              PopupMenuButton<String>(
                                icon: const Icon(LucideIcons.moreHorizontal),
                                onSelected: (status) {
                                  ref
                                      .read(ordersControllerProvider.notifier)
                                      .updateStatus(order.id, status);
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'pending',
                                    child: Text('قيد الانتظار'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'processing',
                                    child: Text('جاري التنفيذ'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'completed',
                                    child: Text('مكتمل'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'cancelled',
                                    child: Text('ملغي'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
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

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;
    switch (status) {
      case 'processing':
        color = Colors.blue;
        text = 'جاري التنفيذ';
        break;
      case 'completed':
        color = Colors.green;
        text = 'مكتمل';
        break;
      case 'cancelled':
        color = Colors.red;
        text = 'ملغي';
        break;
      default:
        color = Colors.amber;
        text = 'قيد الانتظار';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class DataTable2 extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;

  const DataTable2({super.key, required this.columns, required this.rows});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: columns,
          rows: rows,
          headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
        ),
      ),
    );
  }
}
