import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/currency_formatter.dart';
import '../../../core/widgets/feedback_banner.dart';
import '../../../core/widgets/labeled_action_button.dart';
import '../../../data/models/meal.dart';
import '../../../data/models/order.dart';
import '../../../data/repositories/repository_providers.dart';
import '../payment_sheet.dart';
import '../pos_controller.dart';

class OrderPanel extends ConsumerWidget {
  final VoidCallback? onOrderCompleted;
  final VoidCallback? onEditCancelled;

  const OrderPanel({
    super.key,
    this.onOrderCompleted,
    this.onEditCancelled,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final posState = ref.watch(posControllerProvider);
    final allMeals = ref.watch(menuProvider);
    final posController = ref.read(posControllerProvider.notifier);

    final isEditing = posState.isEditing;
    final editingOrder = posState.editingOrder;

    final cartEntries = <(Meal, int, int, double)>[];
    for (final entry in posState.cart.entries) {
      final meal = allMeals.where((m) => m.id == entry.key).firstOrNull;
      if (meal != null) {
        final origQty = posState.originalCart[meal.id] ?? 0;
        final unitPrice = posController.unitPriceForMeal(meal);
        cartEntries.add((meal, entry.value, origQty, unitPrice));
      }
    }

    final double total = posController.calculateCartTotal(allMeals);
    final double originalTotal = editingOrder?.totalAmount ?? 0;
    final double difference = total - originalTotal;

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
                    isEditing
                        ? strings.editingOrderTitle(editingOrder!.displayNumber)
                        : strings.currentOrderTitle,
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

          // Dine-In / Take-Out Toggle (new orders only)
          if (!isEditing)
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                AppTheme.spacingSm,
                AppTheme.spacingMd,
                AppTheme.spacingSm,
              ),
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.border,
                    width: AppTheme.borderWidth,
                  ),
                ),
              ),
              child: Row(
                children: [
                  for (final type in OrderType.values) ...[
                    if (type != OrderType.values.first)
                      const SizedBox(width: AppTheme.spacingXs),
                    Expanded(
                      child: Material(
                        color: posState.orderType == type
                            ? AppTheme.secondary
                            : AppTheme.surfaceMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          side: BorderSide(
                            color: posState.orderType == type
                                ? AppTheme.secondary
                                : AppTheme.borderStrong,
                            width: AppTheme.borderWidth,
                          ),
                        ),
                        child: InkWell(
                          onTap: () => posController.setOrderType(type),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          child: Container(
                            constraints: const BoxConstraints(
                              minHeight: AppTheme.minTouchTarget,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              type.label,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: posState.orderType == type
                                    ? Colors.white
                                    : AppTheme.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

          // Cart Items List
          Expanded(
            child: cartEntries.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingLg),
                      child: Text(
                        strings.emptyOrderMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.inkMuted,
                            ),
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
                      final (meal, qty, origQty, unitPrice) =
                          cartEntries[index];
                      final isNewLine = isEditing && origQty == 0;
                      final addedMoreCount =
                          isEditing && origQty > 0 && qty > origQty
                              ? qty - origQty
                              : 0;

                      return _OrderLineRow(
                        mealName: meal.name,
                        unitPrice: unitPrice,
                        quantity: qty,
                        isNewLine: isNewLine,
                        addedMoreCount: addedMoreCount,
                        showRemoveButton: isEditing,
                        newTagLabel: strings.newTag,
                        addedJustNowLabel: strings.addedJustNow,
                        removeLabel: strings.removeButton,
                        onDecrement: () => posController.decrementMeal(meal.id),
                        onIncrement: () {
                          final result = posController.addMeal(meal);
                          if (result == AddMealResult.insufficientIngredients) {
                            showAppFeedback(
                              context,
                              strings.notEnoughStockFeedback(meal.name),
                              isWarning: true,
                            );
                          } else if (result == AddMealResult.outOfStock) {
                            showAppFeedback(
                              context,
                              strings.cannotAddOutOfStock(meal.name),
                              isWarning: true,
                            );
                          }
                        },
                        onRemove: () => posController.removeMeal(meal.id),
                      );
                    },
                  ),
          ),

          // Footer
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
            child: isEditing
                ? _EditOrderFooter(
                    originalTotal: originalTotal,
                    newTotal: total,
                    difference: difference,
                    hasChanges: posState.hasEditChanges,
                    strings: strings,
                    onCancel: () => _handleCancelEdit(
                      context,
                      ref,
                      posState.hasEditChanges,
                      strings,
                    ),
                    onSave: () => _handleSaveEdit(
                      context,
                      ref,
                      difference,
                      strings,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              strings.totalLabel,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                formatPeso(total),
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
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
    final payment = await PaymentSheet.show(
      context,
      totalAmount: total,
    );
    if (payment == null) return;

    final order = await ref
        .read(posControllerProvider.notifier)
        .completeOrder(payment: payment);

    if (!context.mounted) return;
    onOrderCompleted?.call();

    final totalStr = formatPeso(order.totalAmount);
    final change = order.changeGiven ?? 0;
    final message = (payment.method == PaymentMethod.cash && change > 0)
        ? strings.orderCompletedWithChange(totalStr, formatPeso(change))
        : strings.orderCompletedTitle(totalStr);

    showAppFeedback(context, message, isSuccess: true);
  }

  Future<void> _handleCancelEdit(
    BuildContext context,
    WidgetRef ref,
    bool hasChanges,
    AppStrings strings,
  ) async {
    if (hasChanges) {
      final confirmed = await showConfirmDialog(
        context: context,
        title: strings.discardEditConfirmTitle,
        message: strings.discardEditConfirmBody,
        yesLabel: strings.yesButton,
        noLabel: strings.noButton,
      );
      if (!confirmed) return;
    }

    ref.read(posControllerProvider.notifier).cancelEditing();
    onEditCancelled?.call();
  }

  Future<void> _handleSaveEdit(
    BuildContext context,
    WidgetRef ref,
    double difference,
    AppStrings strings,
  ) async {
    final controller = ref.read(posControllerProvider.notifier);

    if (difference > 0.005) {
      final balanceStr = formatPeso(difference);
      final payment = await PaymentSheet.show(
        context,
        totalAmount: difference,
        title: strings.balanceDueLabel(balanceStr),
      );
      if (payment == null) return;

      final updated = await controller.saveOrderEdit(extraPayment: payment);
      if (!context.mounted) return;
      onOrderCompleted?.call();
      final change = payment.changeGiven;
      final message = (payment.method == PaymentMethod.cash && change > 0)
          ? '${strings.orderUpdatedFeedback(updated.displayNumber)} · ${strings.changeLabel}: ${formatPeso(change)}'
          : strings.orderUpdatedFeedback(updated.displayNumber);
      showAppFeedback(context, message, isSuccess: true);
    } else if (difference < -0.005) {
      final refundAmount = difference.abs();
      final method = await showRefundMethodDialog(
        context,
        refundAmount: refundAmount,
        strings: strings,
      );
      if (method == null) return;

      final updated = await controller.saveOrderEdit(refundMethod: method);
      if (!context.mounted) return;
      onOrderCompleted?.call();
      showAppFeedback(
        context,
        strings.orderRefundedFeedback(
          updated.displayNumber,
          formatPeso(refundAmount),
        ),
        isWarning: true,
      );
    } else {
      final updated = await controller.saveOrderEdit();
      if (!context.mounted) return;
      onOrderCompleted?.call();
      showAppFeedback(
        context,
        strings.orderUpdatedFeedback(updated.displayNumber),
        isSuccess: true,
      );
    }
  }
}

class _EditOrderFooter extends StatelessWidget {
  final double originalTotal;
  final double newTotal;
  final double difference;
  final bool hasChanges;
  final AppStrings strings;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const _EditOrderFooter({
    required this.originalTotal,
    required this.newTotal,
    required this.difference,
    required this.hasChanges,
    required this.strings,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final isRefund = difference < -0.005;
    final isBalanceDue = difference > 0.005;
    final diffSign = isBalanceDue ? '+' : (isRefund ? '-' : '');
    final diffFormatted = '$diffSign${formatPeso(difference.abs())}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TotalRow(
          label: strings.originalTotalLabel,
          value: formatPeso(originalTotal),
          color: AppTheme.inkMuted,
          fontSize: 18,
        ),
        const SizedBox(height: 4),
        _TotalRow(
          label: strings.newTotalLabel,
          value: formatPeso(newTotal),
          color: AppTheme.ink,
          fontSize: 22,
          isBold: true,
        ),
        const SizedBox(height: 4),
        _TotalRow(
          label: strings.differenceLabel,
          value: diffFormatted,
          color: isRefund
              ? AppTheme.warning
              : (isBalanceDue ? AppTheme.primary : AppTheme.inkMuted),
          fontSize: 19,
          isBold: true,
        ),
        const SizedBox(height: AppTheme.spacingXs),
        if (isBalanceDue)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(
                color: AppTheme.primary,
                width: AppTheme.borderWidth,
              ),
            ),
            child: Text(
              strings.balanceDueLabel(formatPeso(difference)),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.primary,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          )
        else if (isRefund)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.warningLight,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(
                color: AppTheme.warning,
                width: AppTheme.borderWidth,
              ),
            ),
            child: Text(
              strings.refundDueLabel(formatPeso(difference.abs())),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.warning,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          )
        else
          Text(
            strings.noPriceChangeLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.inkMuted,
            ),
          ),
        const SizedBox(height: AppTheme.spacingSm),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: LabeledActionButton(
                label: strings.cancelEditingButton,
                variant: ActionButtonVariant.outlined,
                minHeight: AppTheme.primaryButtonHeight,
                onPressed: onCancel,
              ),
            ),
            const SizedBox(width: AppTheme.spacingSm),
            Expanded(
              flex: 3,
              child: LabeledActionButton(
                label: isRefund
                    ? strings.confirmRefundButton
                    : strings.saveChangesButton,
                icon: isRefund
                    ? Icons.currency_exchange
                    : Icons.check_circle_outline,
                variant: isRefund
                    ? ActionButtonVariant.warning
                    : ActionButtonVariant.success,
                minHeight: AppTheme.primaryButtonHeight,
                onPressed: hasChanges ? onSave : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final double fontSize;
  final bool isBold;

  const _TotalRow({
    required this.label,
    required this.value,
    required this.color,
    required this.fontSize,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: AppTheme.ink,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: color,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _OrderLineRow extends StatelessWidget {
  final String mealName;
  final double unitPrice;
  final int quantity;
  final bool isNewLine;
  final int addedMoreCount;
  final bool showRemoveButton;
  final String newTagLabel;
  final String addedJustNowLabel;
  final String removeLabel;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onRemove;

  const _OrderLineRow({
    required this.mealName,
    required this.unitPrice,
    required this.quantity,
    required this.isNewLine,
    required this.addedMoreCount,
    required this.showRemoveButton,
    required this.newTagLabel,
    required this.addedJustNowLabel,
    required this.removeLabel,
    required this.onDecrement,
    required this.onIncrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final lineTotal = unitPrice * quantity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        mealName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.ink,
                        ),
                      ),
                      if (isNewLine)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.successLight,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppTheme.success,
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            newTagLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.success,
                            ),
                          ),
                        )
                      else if (addedMoreCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.successLight,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppTheme.success,
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            '+$addedMoreCount $newTagLabel',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.success,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatPeso(unitPrice)} × $quantity = ${formatPeso(lineTotal)}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.inkMuted,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  if (isNewLine || addedMoreCount > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      addedJustNowLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.success,
                      ),
                    ),
                  ],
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
        ),
        if (showRemoveButton) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRemove,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.danger,
                minimumSize: const Size(AppTheme.minTouchTarget, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.delete_outline, size: 22),
              label: Text(
                removeLabel,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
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
