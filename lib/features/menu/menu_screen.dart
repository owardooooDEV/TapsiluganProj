import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/inventory_item.dart';
import '../../data/models/meal.dart';
import '../../data/repositories/repository_providers.dart';
import 'meal_form_sheet.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  MealCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final meals = ref.watch(menuProvider);
    final inventory = ref.watch(inventoryProvider);

    final filtered = _selectedCategory == null
        ? meals
        : meals.where((m) => m.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.menuTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spacingSm),
            child: LabeledActionButton(
              label: strings.addMealButton,
              icon: Icons.add,
              variant: ActionButtonVariant.primary,
              onPressed: () async {
                final created = await MealFormSheet.show(context);
                if (created != null) {
                  await ref.read(menuProvider.notifier).addMeal(created);
                  if (!context.mounted) return;
                  showAppFeedback(
                    context,
                    strings.mealSavedFeedback(created.name),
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
          // Category Filter Bar
          Container(
            color: AppTheme.surface,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: AppTheme.spacingSm,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _CategoryPill(
                    label: strings.allCategory,
                    isSelected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                  for (final cat in MealCategory.values) ...[
                    const SizedBox(width: AppTheme.spacingXs),
                    _CategoryPill(
                      label: cat.label,
                      isSelected: _selectedCategory == cat,
                      onTap: () => setState(() => _selectedCategory = cat),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(),

          // Menu List (1-col on phone, 2-col on tablet)
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isTablet = constraints.maxWidth >= 720;
                final rowCount =
                    isTablet ? (filtered.length / 2).ceil() : filtered.length;

                return ListView.separated(
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  itemCount: rowCount,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTheme.spacingSm),
                  itemBuilder: (context, index) {
                    if (!isTablet) {
                      return _buildMealCard(
                        context,
                        filtered[index],
                        inventory,
                        strings,
                      );
                    }
                    final firstIndex = index * 2;
                    final secondIndex = firstIndex + 1;
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildMealCard(
                              context,
                              filtered[firstIndex],
                              inventory,
                              strings,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingSm),
                          Expanded(
                            child: secondIndex < filtered.length
                                ? _buildMealCard(
                                    context,
                                    filtered[secondIndex],
                                    inventory,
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

  Widget _buildMealCard(
    BuildContext context,
    Meal meal,
    List<InventoryItem> inventory,
    AppStrings strings,
  ) {
    return _MenuMealCard(
      meal: meal,
      inventory: inventory,
      strings: strings,
      onToggleOutOfStock: () async {
        final updated = meal.copyWith(
          isManuallyOutOfStock: !meal.isManuallyOutOfStock,
        );
        await ref.read(menuProvider.notifier).updateMeal(updated);
      },
      onEdit: () async {
        final edited = await MealFormSheet.show(
          context,
          existingMeal: meal,
        );
        if (edited != null) {
          await ref.read(menuProvider.notifier).updateMeal(edited);
          if (!context.mounted) return;
          showAppFeedback(
            context,
            strings.mealSavedFeedback(edited.name),
            isSuccess: true,
          );
        }
      },
      onDelete: () async {
        final confirmed = await showConfirmDialog(
          context: context,
          title: strings.removeMealConfirmTitle(meal.name),
          message: strings.removeMealConfirmBody,
          yesLabel: strings.yesButton,
          noLabel: strings.noButton,
        );
        if (confirmed) {
          await ref.read(menuProvider.notifier).deleteMeal(meal.id);
          if (!context.mounted) return;
          showAppFeedback(
            context,
            strings.mealRemovedFeedback(meal.name),
          );
        }
      },
    );
  }
}

class _MenuMealCard extends StatelessWidget {
  final Meal meal;
  final List<InventoryItem> inventory;
  final AppStrings strings;
  final VoidCallback onToggleOutOfStock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MenuMealCard({
    required this.meal,
    required this.inventory,
    required this.strings,
    required this.onToggleOutOfStock,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ingredientSummary = meal.ingredients.map((ing) {
      final inv =
          inventory.where((i) => i.id == ing.inventoryItemId).firstOrNull;
      final qty = ing.quantityPerMeal;
      final qtyStr =
          (qty - qty.roundToDouble()).abs() < 0.01
              ? qty.round().toString()
              : qty.toStringAsFixed(1);
      return '$qtyStr ${inv?.name ?? ing.inventoryItemId}';
    }).join(', ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Meal Thumbnail or Category Badge
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryLight,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: AppTheme.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: meal.photoPath != null
                      ? Image.asset(
                          meal.photoPath!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            meal.category.icon,
                            size: 36,
                            color: AppTheme.secondary,
                          ),
                        )
                      : Icon(
                          meal.category.icon,
                          size: 36,
                          color: AppTheme.secondary,
                        ),
                ),
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${meal.category.label} • ${formatPeso(meal.price)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                      if (ingredientSummary.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Uses: $ingredientSummary',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingSm),
            Wrap(
              spacing: AppTheme.spacingXs,
              runSpacing: AppTheme.spacingXs,
              children: [
                LabeledActionButton(
                  label: meal.isManuallyOutOfStock
                      ? strings.outOfStockBadge
                      : strings.availableLabel,
                  icon: meal.isManuallyOutOfStock
                      ? Icons.block
                      : Icons.check_circle_outline,
                  variant: meal.isManuallyOutOfStock
                      ? ActionButtonVariant.danger
                      : ActionButtonVariant.outlined,
                  onPressed: onToggleOutOfStock,
                ),
                LabeledActionButton(
                  label: strings.editButton,
                  icon: Icons.edit_outlined,
                  variant: ActionButtonVariant.outlined,
                  onPressed: onEdit,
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
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryPill({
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
