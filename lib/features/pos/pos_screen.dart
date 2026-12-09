import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/meal.dart';
import '../../data/repositories/repository_providers.dart';
import '../orders/order_history_screen.dart';
import 'payment_sheet.dart';
import 'pos_controller.dart';
import 'widgets/meal_card.dart';
import 'widgets/order_panel.dart';

class PosScreen extends ConsumerWidget {
  final VoidCallback? onOpenPastOrders;
  final VoidCallback? onOpenInventory;

  const PosScreen({
    super.key,
    this.onOpenPastOrders,
    this.onOpenInventory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final posState = ref.watch(posControllerProvider);
    final meals = ref.watch(menuProvider);
    final inventory = ref.watch(inventoryProvider);
    final posController = ref.read(posControllerProvider.notifier);

    final lowStockCount = inventory
        .where((i) => i.isLowStock || i.isOutOfStock)
        .length;

    final filteredMeals = posState.selectedCategory == null
        ? meals
        : meals
            .where((m) => m.category == posState.selectedCategory)
            .toList();

    final double cartTotal = posController.calculateCartTotal(meals);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.posTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spacingSm),
            child: LabeledActionButton(
              label: strings.pastOrdersButton,
              icon: Icons.history,
              variant: ActionButtonVariant.outlined,
              onPressed: onOpenPastOrders ??
                  () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OrderHistoryScreen(),
                      ),
                    );
                  },
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTabletLayout = constraints.maxWidth >= 720;
          final gridWidth =
              isTabletLayout ? constraints.maxWidth - 380 : constraints.maxWidth;
          final crossAxisCount = _calculateColumns(gridWidth);

          final mealBrowser = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Calm Low-Stock Banner
              if (lowStockCount > 0)
                Material(
                  color: AppTheme.warningLight,
                  child: InkWell(
                    onTap: onOpenInventory,
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: AppTheme.minTouchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingMd,
                        vertical: 12,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppTheme.warning,
                            width: AppTheme.borderWidth,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            color: AppTheme.warning,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              strings.lowStockBannerText(lowStockCount),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.warning,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppTheme.warning,
                            size: 26,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Text-Only Category Filter Row
              _CategoryFilterBar(
                selectedCategory: posState.selectedCategory,
                allLabel: strings.allCategory,
                onSelect: posController.selectCategory,
              ),
              const Divider(),

              // Meal Cards Grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: AppTheme.spacingSm,
                    crossAxisSpacing: AppTheme.spacingSm,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: filteredMeals.length,
                  itemBuilder: (context, index) {
                    final meal = filteredMeals[index];
                    final qtyInCart = posState.cart[meal.id] ?? 0;
                    final isOutOfStock =
                        posController.isMealOutOfStock(meal, inventory);

                    return MealCard(
                      meal: meal,
                      quantityInCart: qtyInCart,
                      isOutOfStock: isOutOfStock,
                      outOfStockLabel: strings.outOfStockBadge,
                      onTap: () {
                        final result = posController.addMeal(meal);
                        switch (result) {
                          case AddMealResult.added:
                            showAppFeedback(
                              context,
                              strings.addedMealFeedback(meal.name),
                            );
                          case AddMealResult.outOfStock:
                            showAppFeedback(
                              context,
                              strings.cannotAddOutOfStock(meal.name),
                              isWarning: true,
                            );
                          case AddMealResult.insufficientIngredients:
                            showAppFeedback(
                              context,
                              strings.notEnoughStockFeedback(meal.name),
                              isWarning: true,
                            );
                        }
                      },
                    );
                  },
                ),
              ),

              // Phone-only Sticky Bottom Order Bar
              if (!isTabletLayout)
                _PhoneBottomOrderBar(
                  itemCount: posState.totalItemCount,
                  totalAmount: cartTotal,
                  onViewOrder: () => _openOrderBottomSheet(context),
                  onCompleteOrder: posState.isEmpty
                      ? null
                      : () => _completeOrderFromPhoneBar(
                            context,
                            ref,
                            cartTotal,
                            strings,
                          ),
                ),
            ],
          );

          if (!isTabletLayout) {
            return mealBrowser;
          }

          return Row(
            children: [
              Expanded(child: mealBrowser),
              Container(
                width: 380,
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: AppTheme.borderStrong,
                      width: AppTheme.borderWidth,
                    ),
                  ),
                ),
                child: const OrderPanel(),
              ),
            ],
          );
        },
      ),
    );
  }

  int _calculateColumns(double width) {
    if (width >= 900) return 4;
    if (width >= 560) return 3;
    return 2;
  }

  void _openOrderBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        return SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.85,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Consumer(
                        builder: (context, ref, _) {
                          final strings = ref.watch(appStringsProvider);
                          return LabeledActionButton(
                            label: strings.closeButton,
                            icon: Icons.close,
                            variant: ActionButtonVariant.outlined,
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: OrderPanel(
                    onOrderCompleted: () {
                      if (Navigator.of(sheetContext).canPop()) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _completeOrderFromPhoneBar(
    BuildContext context,
    WidgetRef ref,
    double total,
    AppStrings strings,
  ) async {
    final cashReceived = await PaymentSheet.show(
      context,
      totalAmount: total,
    );
    if (cashReceived == null) return;

    final order = await ref
        .read(posControllerProvider.notifier)
        .completeOrder(amountReceived: cashReceived);

    if (!context.mounted) return;
    final totalStr = formatPeso(order.totalAmount);
    final change = order.changeGiven ?? 0;
    final message = change > 0
        ? strings.orderCompletedWithChange(totalStr, formatPeso(change))
        : strings.orderCompletedTitle(totalStr);

    showAppFeedback(context, message, isSuccess: true);
  }
}

class _CategoryFilterBar extends StatelessWidget {
  final MealCategory? selectedCategory;
  final String allLabel;
  final ValueChanged<MealCategory?> onSelect;

  const _CategoryFilterBar({
    required this.selectedCategory,
    required this.allLabel,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingSm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterChipButton(
              label: allLabel,
              isSelected: selectedCategory == null,
              onTap: () => onSelect(null),
            ),
            for (final category in MealCategory.values) ...[
              const SizedBox(width: AppTheme.spacingXs),
              _FilterChipButton(
                label: category.label,
                isSelected: selectedCategory == category,
                onTap: () => onSelect(category),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppTheme.primary : AppTheme.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(
          color: isSelected ? AppTheme.primary : AppTheme.borderStrong,
          width: AppTheme.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTheme.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppTheme.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneBottomOrderBar extends ConsumerWidget {
  final int itemCount;
  final double totalAmount;
  final VoidCallback onViewOrder;
  final VoidCallback? onCompleteOrder;

  const _PhoneBottomOrderBar({
    required this.itemCount,
    required this.totalAmount,
    required this.onViewOrder,
    required this.onCompleteOrder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingSm),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          top: BorderSide(
            color: AppTheme.borderStrong,
            width: 2,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledActionButton(
            label:
                '${strings.viewOrder} (${strings.itemsCount(itemCount)}) ${formatPeso(totalAmount)}',
            icon: Icons.receipt_long_outlined,
            variant: ActionButtonVariant.outlined,
            minHeight: AppTheme.minTouchTarget,
            expand: true,
            onPressed: onViewOrder,
          ),
          if (onCompleteOrder != null) ...[
            const SizedBox(height: AppTheme.spacingXs),
            LabeledActionButton(
              label: strings.completeOrder,
              icon: Icons.check_circle_outline,
              variant: ActionButtonVariant.success,
              minHeight: AppTheme.primaryButtonHeight,
              expand: true,
              onPressed: onCompleteOrder,
            ),
          ],
        ],
      ),
    );
  }
}
