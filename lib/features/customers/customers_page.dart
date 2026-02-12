import 'package:flutter/material.dart';
import 'package:store_admin_flutter/core/ui/responsive_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'customers_controller.dart';

class CustomersPage extends ConsumerWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(customersProvider);

    return ResponsivePage(
      builder: (context, params) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'العملاء',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'عرض وإدارة بيانات العملاء المسجلين في المتجر',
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
                child: customersAsync.when(
                  data: (customers) {
                    if (customers.isEmpty) {
                      return const Center(
                        child: Text('لا يوجد عملاء حتى الآن'),
                      );
                    }
                    return DataTable2(
                      columns: const [
                        DataColumn(label: Text('الاسم')),
                        DataColumn(label: Text('البريد الإلكتروني')),
                        DataColumn(label: Text('رقم الهاتف')),
                        DataColumn(label: Text('عدد الطلبات')),
                        DataColumn(label: Text('تاريخ التسجيل')),
                        DataColumn(label: Text('إجراءات')),
                      ],
                      rows: customers.map((customer) {
                        return DataRow(
                          cells: [
                            DataCell(Text(customer.name)),
                            DataCell(Text(customer.email ?? '-')),
                            DataCell(Text(customer.phone ?? '-')),
                            DataCell(Text(customer.ordersCount.toString())),
                            DataCell(
                              Text(customer.createdAt.toString().split(' ')[0]),
                            ),
                            DataCell(
                              IconButton(
                                icon: const Icon(
                                  LucideIcons.trash2,
                                  size: 18,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  // Confirm deletion dialog could be added here
                                  ref
                                      .read(
                                        customersControllerProvider.notifier,
                                      )
                                      .deleteCustomer(customer.id);
                                },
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
