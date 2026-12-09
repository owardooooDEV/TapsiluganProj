import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/inventory_item.dart';
import '../../data/repositories/repository_providers.dart';
import 'inventory_item_form_sheet.dart';
import 'stock_adjust_sheet.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final items = ref.watch(inventoryProvider);

    // Sort low/out-of-stock items to the top so they are immediately visible.
    final sorted = List.of(items)
      ..sort((a, b) {
        final aScore = a.isOutOfStock ? 0 : (a.isLowStock ? 1 : 2);
        final bScore = b.isOutOfStock ? 0 : (b.isLowStock ? 1 : 2);
        if (aScore != bScore) return aScore.compareTo(bScore);
        return a.name.compareTo(b.name);
      });

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.inventoryTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spacingSm),
            child: LabeledActionButton(
              label: strings.addInventoryItemButton,
              icon: Icons.add,
              variant: ActionButtonVariant.primary,
              onPressed: () async {
                final created = await InventoryItemFormSheet.show(context);
                if (created != null) {
                  await ref.read(inventoryProvider.notifier).addItem(created);
                  if (!context.mounted) return;
                  showAppFeedback(
                    context,
                    strings.stockUpdatedFeedback(
                      created.name,
                      created.formattedQuantity,
                    ),
                    isSuccess: true,
                  );
                }
              },
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        itemCount: sorted.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppTheme.spacingSm),
        itemBuilder: (context, index) {
          final item = sorted[index];
          return _InventoryCard(
            item: item,
            strings: strings,
            onAdjust: (isAdding) async {
              final result = await StockAdjustSheet.show(
                context,
                item: item,
                isAdding: isAdding,
              );
              if (result == null) return;
              await ref.read(inventoryProvider.notifier).adjustStock(
                    itemId: item.id,
                    delta: result.delta,
                    reason: result.reason,
                  );
              if (!context.mounted) return;
              final updated = ref
                  .read(inventoryProvider)
                  .where((i) => i.id == item.id)
                  .firstOrNull;
              if (updated != null) {
                showAppFeedback(
                  context,
                  strings.stockUpdatedFeedback(
                    updated.name,
                    updated.formattedQuantity,
                  ),
                  isSuccess: true,
                );
              }
            },
            onDelete: () async {
              final confirmed = await showConfirmDialog(
                context: context,
                title: strings.removeItemConfirmTitle(item.name),
                message: strings.removeItemConfirmBody,
                yesLabel: strings.yesButton,
                noLabel: strings.noButton,
              );
              if (confirmed) {
                await ref
                    .read(inventoryProvider.notifier)
                    .deleteItem(item.id);
              }
            },
          );
        },
      ),
    );
  }
}

class _InventoryCard extends StatelessWidget {
  final InventoryItem item;
  final AppStrings strings;
  final ValueChanged<bool> onAdjust;
  final VoidCallback onDelete;

  const _InventoryCard({
    required this.item,
    required this.strings,
    required this.onAdjust,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor = item.isOutOfStock
        ? AppTheme.danger
        : item.isLowStock
            ? AppTheme.warning
            : AppTheme.border;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: borderColor,
          width: (item.isOutOfStock || item.isLowStock) ? 2 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.formattedQuantity,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: item.isOutOfStock
                            ? AppTheme.danger
                            : item.isLowStock
                                ? AppTheme.warning
                                : AppTheme.success,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    if (item.costPerUnit != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Cost: ${formatPeso(item.costPerUnit!)} / ${item.unit.label}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.isOutOfStock)
                _StatusBadge(
                  label: strings.outOfStockBadge,
                  bg: AppTheme.dangerLight,
                  fg: AppTheme.danger,
                )
              else if (item.isLowStock)
                _StatusBadge(
                  label: strings.lowStockBadge,
                  bg: AppTheme.warningLight,
                  fg: AppTheme.warning,
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Wrap(
            spacing: AppTheme.spacingXs,
            runSpacing: AppTheme.spacingXs,
            children: [
              LabeledActionButton(
                label: strings.addStockButton,
                icon: Icons.add,
                variant: ActionButtonVariant.success,
                onPressed: () => onAdjust(true),
              ),
              LabeledActionButton(
                label: strings.reduceStockButton,
                icon: Icons.remove,
                variant: ActionButtonVariant.outlined,
                onPressed: item.quantity <= 0 ? null : () => onAdjust(false),
              ),
              LabeledActionButton(
                label: strings.deleteButton,
                icon: Icons.delete_outline,
                variant: ActionButtonVariant.outlined,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _StatusBadge({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: fg),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
