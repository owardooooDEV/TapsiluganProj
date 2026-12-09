import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/repository_providers.dart';
import 'features/inventory/inventory_screen.dart';
import 'features/menu/menu_screen.dart';
import 'features/orders/order_history_screen.dart';
import 'features/pos/pos_screen.dart';
import 'features/summary/summary_screen.dart';

class TapsihanApp extends ConsumerStatefulWidget {
  const TapsihanApp({super.key});

  @override
  ConsumerState<TapsihanApp> createState() => _TapsihanAppState();
}

class _TapsihanAppState extends ConsumerState<TapsihanApp> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final inventory = ref.watch(inventoryProvider);
    final lowStockCount = inventory
        .where((i) => i.isLowStock || i.isOutOfStock)
        .length;

    return MaterialApp(
      title: 'Tapsihan POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Builder(
        builder: (navContext) {
          return Scaffold(
            body: IndexedStack(
              index: _selectedTabIndex,
              children: [
                PosScreen(
                  onOpenPastOrders: () {
                    Navigator.of(navContext).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OrderHistoryScreen(),
                      ),
                    );
                  },
                  onOpenInventory: () => setState(() => _selectedTabIndex = 2),
                ),
                const MenuScreen(),
                const InventoryScreen(),
                const SummaryScreen(),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppTheme.borderStrong,
                    width: AppTheme.borderWidth,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _selectedTabIndex,
                onDestinationSelected: (index) {
                  setState(() => _selectedTabIndex = index);
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.point_of_sale_outlined),
                    selectedIcon: const Icon(Icons.point_of_sale),
                    label: strings.tabOrders,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.restaurant_menu_outlined),
                    selectedIcon: const Icon(Icons.restaurant_menu),
                    label: strings.tabMenu,
                  ),
                  NavigationDestination(
                    icon: Badge.count(
                      count: lowStockCount,
                      isLabelVisible: lowStockCount > 0,
                      backgroundColor: AppTheme.warning,
                      textColor: Colors.white,
                      child: const Icon(Icons.inventory_2_outlined),
                    ),
                    selectedIcon: Badge.count(
                      count: lowStockCount,
                      isLabelVisible: lowStockCount > 0,
                      backgroundColor: AppTheme.warning,
                      textColor: Colors.white,
                      child: const Icon(Icons.inventory_2),
                    ),
                    label: strings.tabInventory,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.assessment_outlined),
                    selectedIcon: const Icon(Icons.assessment),
                    label: strings.tabSummary,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
