import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/inventory_item.dart';
import '../../data/repositories/repository_providers.dart';
import 'inventory_item_form_sheet.dart';
import 'inventory_transactions_screen.dart';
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

    final firstMissingCost =
        items.where((i) => i.costPerUnit == null).firstOrNull;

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
                final result = await InventoryItemFormSheet.show(context);
                if (result?.savedItem != null) {
                  await ref
                      .read(inventoryProvider.notifier)
                      .addItem(result!.savedItem!);
                  if (!context.mounted) return;
                  showAppFeedback(
                    context,
                    strings.stockUpdatedFeedback(
                      result.savedItem!.name,
                      result.savedItem!.formattedQuantity,
                    ),
                    isSuccess: true,
                  );
                }
              },
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingMd,
              AppTheme.spacingSm,
              AppTheme.spacingMd,
              0,
            ),
            child: LabeledActionButton(
              label: strings.stockLogButton,
              icon: Icons.receipt_long_outlined,
              variant: ActionButtonVariant.outlined,
              expand: true,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const InventoryTransactionsScreen(),
                  ),
                );
              },
            ),
          ),
          if (firstMissingCost != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                AppTheme.spacingSm,
                AppTheme.spacingMd,
                0,
              ),
              child: Material(
                color: AppTheme.warningLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  side: const BorderSide(
                    color: AppTheme.warning,
                    width: AppTheme.borderWidth,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  onTap: () async {
                    final result = await InventoryItemFormSheet.show(
                      context,
                      existingItem: firstMissingCost,
                    );
                    if (result == null) return;
                    if (result.deleted) {
                      await ref
                          .read(inventoryProvider.notifier)
                          .deleteItem(firstMissingCost.id);
                    } else if (result.savedItem != null) {
                      await ref
                          .read(inventoryProvider.notifier)
                          .updateItem(result.savedItem!);
                      if (!context.mounted) return;
                      showAppFeedback(
                        context,
                        strings.stockUpdatedFeedback(
                          result.savedItem!.name,
                          result.savedItem!.formattedQuantity,
                        ),
                        isSuccess: true,
                      );
                    }
                  },
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppTheme.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingMd,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppTheme.warning,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            strings.setCostHintBanner,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.warning,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppTheme.warning,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 720;
          final rowCount = isTablet ? (sorted.length / 2).ceil() : sorted.length;

          return ListView.separated(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            itemCount: rowCount,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppTheme.spacingSm),
            itemBuilder: (context, index) {
              if (!isTablet) {
                return _buildCard(context, ref, sorted[index], strings);
              }
              final firstIndex = index * 2;
              final secondIndex = firstIndex + 1;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _buildCard(
                        context,
                        ref,
                        sorted[firstIndex],
                        strings,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingSm),
                    Expanded(
                      child: secondIndex < sorted.length
                          ? _buildCard(
                              context,
                              ref,
                              sorted[secondIndex],
                              strings,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              );
            },
          );
        },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    WidgetRef ref,
    InventoryItem item,
    AppStrings strings,
  ) {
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
      onTapCard: () async {
        final result = await InventoryItemFormSheet.show(
          context,
          existingItem: item,
        );
        if (result == null) return;
        if (result.deleted) {
          await ref.read(inventoryProvider.notifier).deleteItem(item.id);
        } else if (result.savedItem != null) {
          await ref
              .read(inventoryProvider.notifier)
              .updateItem(result.savedItem!);
          if (!context.mounted) return;
          showAppFeedback(
            context,
            strings.stockUpdatedFeedback(
              result.savedItem!.name,
              result.savedItem!.formattedQuantity,
            ),
            isSuccess: true,
          );
        }
      },
    );
  }
}

class _InventoryCard extends StatelessWidget {
  final InventoryItem item;
  final AppStrings strings;
  final ValueChanged<bool> onAdjust;
  final VoidCallback onTapCard;

  const _InventoryCard({
    required this.item,
    required this.strings,
    required this.onAdjust,
    required this.onTapCard,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor = item.isOutOfStock
        ? AppTheme.danger
        : item.isLowStock
            ? AppTheme.warning
            : AppTheme.border;

    return Material(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(
          color: borderColor,
          width: (item.isOutOfStock || item.isLowStock) ? 2 : 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTapCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              const SizedBox(height: AppTheme.spacingMd),
              Wrap(
                spacing: AppTheme.spacingMd, // >= 16dp spacing
                runSpacing: AppTheme.spacingSm,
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
                ],
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: fg, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}
