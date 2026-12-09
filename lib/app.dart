import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/pos/pos_screen.dart';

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

    return MaterialApp(
      title: 'Tapsihan POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        body: IndexedStack(
          index: _selectedTabIndex,
          children: [
            PosScreen(
              onOpenPastOrders: () => setState(() => _selectedTabIndex = 3),
            ),
            _PlaceholderTabScreen(title: strings.comingSoonTitle(strings.tabMenu)),
            _PlaceholderTabScreen(
              title: strings.comingSoonTitle(strings.tabInventory),
            ),
            _PlaceholderTabScreen(
              title: strings.comingSoonTitle(strings.tabSummary),
            ),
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
                icon: const Icon(Icons.inventory_2_outlined),
                selectedIcon: const Icon(Icons.inventory_2),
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
      ),
    );
  }
}

class _PlaceholderTabScreen extends StatelessWidget {
  final String title;

  const _PlaceholderTabScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
    );
  }
}
