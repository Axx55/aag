import 'package:flutter/material.dart';

import 'package:store_admin_flutter/core/ui/responsive_page.dart';

class DashboardOverviewPage extends StatelessWidget {
  const DashboardOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsivePage(
      builder: (context, params) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مرحباً، مدير المتجر',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            // Stats Cards
            if (params.isMobile)
              Column(
                children: const [
                  _StatCard(
                    title: 'إجمالي المبيعات',
                    value: '245,000 ر.س',
                    icon: Icons.monetization_on,
                    color: Colors.amber,
                  ),
                  SizedBox(height: 16),
                  _StatCard(
                    title: 'الطلبات الجديدة',
                    value: '12',
                    icon: Icons.shopping_bag,
                    color: Colors.blue,
                  ),
                  SizedBox(height: 16),
                  _StatCard(
                    title: 'المنتجات',
                    value: '3,450',
                    icon: Icons.inventory_2,
                    color: Colors.green,
                  ),
                ],
              )
            else
              const Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'إجمالي المبيعات',
                      value: '245,000 ر.س',
                      icon: Icons.monetization_on,
                      color: Colors.amber,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _StatCard(
                      title: 'الطلبات الجديدة',
                      value: '12',
                      icon: Icons.shopping_bag,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _StatCard(
                      title: 'المنتجات',
                      value: '3,450',
                      icon: Icons.inventory_2,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 32),
            // Placeholder for Chart
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: const Center(
                  child: Text('الرسم البياني للمبيعات (قريباً)'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
        ],
      ),
    );
  }
}
