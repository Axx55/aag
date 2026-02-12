import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../auth/auth_controller.dart';
import '../settings/settings_controller.dart';

class DashboardSidebar extends ConsumerWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;

  const DashboardSidebar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    // Use the store name from DB, fallback to 'متجر النخبة' if loading or null
    final storeName = settingsAsync.value?.storeName ?? 'متجر النخبة';

    return Container(
      width: 280, // Slightly wider for better ease of reading
      color: Colors.white,
      child: Column(
        children: [
          // Header section
          Container(
            height: 180,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo placeholder or Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFC5A059,
                    ).withOpacity(0.1), // Gentle gold background
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.store,
                    size: 40,
                    color: Color(0xFFC5A059),
                  ),
                ),
                const SizedBox(height: 16),
                // Store Name
                Text(
                  storeName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF2D3748), // Dark grey/blue for readability
                  ),
                  textAlign: TextAlign.center,
                ),
                // Subtitle
                Text(
                  'لوحة التحكم',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              children: [
                _buildGroupTitle('إدارة المتجر'),
                const SizedBox(height: 8),
                _buildMenuItem(0, 'لوحة التحكم', LucideIcons.layoutDashboard),
                _buildMenuItem(1, 'الأقسام', LucideIcons.layoutGrid),
                _buildMenuItem(2, 'المنتجات', LucideIcons.package),
                _buildMenuItem(3, 'الطلبات', LucideIcons.shoppingBag),
                _buildMenuItem(4, 'العملاء', LucideIcons.users),

                const SizedBox(height: 24),
                _buildGroupTitle('الحساب'),
                const SizedBox(height: 8),
                _buildMenuItem(5, 'الإعدادات', LucideIcons.settings),
              ],
            ),
          ),

          // Footer / Logout
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: _buildMenuItem(
              -1,
              'تسجيل الخروج',
              LucideIcons.logOut,
              isLogout: true,
              onTap: () => ref.read(authProvider.notifier).signOut(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    int index,
    String title,
    IconData icon, {
    bool isLogout = false,
    VoidCallback? onTap,
  }) {
    final isSelected = index == selectedIndex;

    // Colors matching "current control panel" - Gold/Amber accent
    final activeColor = const Color(0xFFC5A059);
    final inactiveColor = Colors.grey.shade600;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: onTap ?? () => onDestinationSelected(index),
        leading: Icon(
          icon,
          color: isSelected
              ? activeColor
              : (isLogout ? Colors.red.shade400 : inactiveColor),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? activeColor
                : (isLogout ? Colors.red.shade400 : inactiveColor),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        selected: isSelected,
        selectedTileColor: activeColor.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        dense: true,
      ),
    );
  }
}
