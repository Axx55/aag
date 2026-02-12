import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../settings/settings_controller.dart';
import 'dashboard_sidebar.dart';

class DashboardLayout extends ConsumerWidget {
  final Widget child;

  const DashboardLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Desktop breakpoint
        final isDesktop = constraints.maxWidth >= 900;
        final selectedIndex = _calculateSelectedIndex(context);

        // Fetch store name for AppBar (mobile)
        final settingsAsync = ref.watch(settingsProvider);
        final storeName = settingsAsync.value?.storeName ?? 'متجر النخبة';

        if (isDesktop) {
          // Desktop Layout: Permanent Sidebar
          return Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardSidebar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) =>
                      _onItemTapped(index, context),
                ),
                VerticalDivider(
                  thickness: 1,
                  width: 1,
                  color: Colors.grey.shade200,
                ),
                Expanded(child: child),
              ],
            ),
          );
        } else {
          // Mobile/Tablet Layout: Drawer
          return Scaffold(
            appBar: AppBar(
              title: Text(
                storeName,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black),
              leading: Builder(
                builder: (context) {
                  return IconButton(
                    icon: const Icon(LucideIcons.menu),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                  );
                },
              ),
            ),
            drawer: Drawer(
              backgroundColor: Colors.white,
              elevation: 0,
              child: DashboardSidebar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  // Close drawer on selection
                  Navigator.pop(context);
                  _onItemTapped(index, context);
                },
              ),
            ),
            body: child,
          );
        }
      },
    );
  }

  static int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/categories')) return 1;
    if (location.startsWith('/products')) return 2;
    if (location.startsWith('/orders')) return 3;
    if (location.startsWith('/customers')) return 4;
    if (location.startsWith('/settings')) return 5;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/categories');
        break;
      case 2:
        context.go('/products');
        break;
      case 3:
        context.go('/orders');
        break;
      case 4:
        context.go('/customers');
        break;
      case 5:
        context.go('/settings');
        break;
      case -1:
        // Handled by sidebar logout button internally or passed here if needed,
        // but sidebar calls ref.read(authProvider).signOut() directly.
        break;
    }
  }
}
