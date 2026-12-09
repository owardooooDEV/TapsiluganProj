import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/currency_formatter.dart';
import '../../../core/widgets/feedback_banner.dart';
import '../../../core/widgets/labeled_action_button.dart';
import '../../../data/models/meal.dart';
import '../../../data/repositories/repository_providers.dart';
import '../payment_sheet.dart';
import '../pos_controller.dart';

class OrderPanel extends ConsumerWidget {
  final VoidCallback? onOrderCompleted;

  const OrderPanel({
    super.key,
    this.onOrderCompleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final posState = ref.watch(posControllerProvider);
    final allMeals = ref.watch(menuProvider);
    final posController = ref.read(posControllerProvider.notifier);

    final cartEntries = <(Meal, int)>[];
    for (final entry in posState.cart.entries) {
      final meal = allMeals.where((m) => m.id == entry.key).firstOrNull;
      if (meal != null) {
        cartEntries.add((meal, entry.value));
      }
    }

    final double total = posController.calculateCartTotal(allMeals);

    return Container(
      color: AppTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: AppTheme.spacingSm,
            ),
            decoration: const BoxDecoration(
              color: AppTheme.surfaceMuted,
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.border,
                  width: AppTheme.borderWidth,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    strings.currentOrderTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  strings.itemsCount(posState.totalItemCount),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.inkMuted,
                  ),
                ),
              ],
            ),
          ),

          // Cart Items List
          Expanded(
            child: cartEntries.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingLg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.receipt_long_outlined,
                            size: 52,
                            color: AppTheme.inkMuted,
                          ),
                          const SizedBox(height: AppTheme.spacingSm),
                          Text(
                            strings.emptyOrderTitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            strings.emptyOrderHint,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    itemCount: cartEntries.length,
                    separatorBuilder: (_, _) => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(),
                    ),
                    itemBuilder: (context, index) {
                      final (meal, qty) = cartEntries[index];
                      return _OrderLineRow(
                        meal: meal,
                        quantity: qty,
                        onDecrement: () => posController.decrementMeal(meal.id),
                        onIncrement: () {
                          final result = posController.addMeal(meal);
                          if (result == AddMealResult.insufficientIngredients) {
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

          // Footer: Total + Clear / Complete Buttons
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: const BoxDecoration(
              color: AppTheme.surfaceMuted,
              border: Border(
                top: BorderSide(
                  color: AppTheme.borderStrong,
                  width: AppTheme.borderWidth,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.totalLabel,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      formatPeso(total),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: LabeledActionButton(
                        label: strings.clearOrder,
                        icon: Icons.delete_outline,
                        variant: ActionButtonVariant.outlined,
                        minHeight: AppTheme.primaryButtonHeight,
                        onPressed: cartEntries.isEmpty
                            ? null
                            : () async {
                                final confirmed = await showConfirmDialog(
                                  context: context,
                                  title: strings.clearOrderConfirmTitle,
                                  message: strings.clearOrderConfirmBody,
                                  yesLabel: strings.yesButton,
                                  noLabel: strings.noButton,
                                );
                                if (confirmed) {
                                  posController.clearOrder();
                                }
                              },
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingSm),
                    Expanded(
                      flex: 3,
                      child: LabeledActionButton(
                        label: strings.completeOrder,
                        icon: Icons.check_circle_outline,
                        variant: ActionButtonVariant.success,
                        minHeight: AppTheme.primaryButtonHeight,
                        onPressed: cartEntries.isEmpty
                            ? null
                            : () => _handleCompleteOrder(
                                  context,
                                  ref,
                                  total,
                                  strings,
                                ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCompleteOrder(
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
    onOrderCompleted?.call();

    final totalStr = formatPeso(order.totalAmount);
    final change = order.changeGiven ?? 0;
    final message = change > 0
        ? strings.orderCompletedWithChange(totalStr, formatPeso(change))
        : strings.orderCompletedTitle(totalStr);

    showAppFeedback(context, message, isSuccess: true);
  }
}

class _OrderLineRow extends StatelessWidget {
  final Meal meal;
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _OrderLineRow({
    required this.meal,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    final lineTotal = meal.price * quantity;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meal.name,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${formatPeso(meal.price)} × $quantity = ${formatPeso(lineTotal)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.inkMuted,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppTheme.spacingXs),
        _QtyStepButton(
          icon: Icons.remove,
          tooltip: 'Minus',
          onTap: onDecrement,
        ),
        Container(
          width: 44,
          alignment: Alignment.center,
          child: Text(
            '$quantity',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
        _QtyStepButton(
          icon: Icons.add,
          tooltip: 'Plus',
          onTap: onIncrement,
        ),
      ],
    );
  }
}

class _QtyStepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _QtyStepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        side: const BorderSide(
          color: AppTheme.borderStrong,
          width: AppTheme.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: SizedBox(
          width: AppTheme.minTouchTarget,
          height: AppTheme.minTouchTarget,
          child: Icon(
            icon,
            size: 28,
            color: AppTheme.ink,
            semanticLabel: tooltip,
          ),
        ),
      ),
    );
  }
}
