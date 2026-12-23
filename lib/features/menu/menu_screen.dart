import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../core/widgets/meal_photo_widget.dart';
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
                final result = await MealFormSheet.show(context);
                if (result?.savedMeal != null) {
                  await ref
                      .read(menuProvider.notifier)
                      .addMeal(result!.savedMeal!);
                  if (!context.mounted) return;
                  showAppFeedback(
                    context,
                    strings.mealSavedFeedback(result.savedMeal!.name),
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
          // Text-only Category Filter Bar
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
      onToggleAvailable: (available) async {
        final updated = meal.copyWith(isManuallyOutOfStock: !available);
        await ref.read(menuProvider.notifier).updateMeal(updated);
      },
      onEdit: () async {
        final result = await MealFormSheet.show(
          context,
          existingMeal: meal,
        );
        if (result == null) return;
        if (result.deleted) {
          await ref.read(menuProvider.notifier).deleteMeal(meal.id);
          if (!context.mounted) return;
          showAppFeedback(
            context,
            strings.mealRemovedFeedback(meal.name),
          );
        } else if (result.savedMeal != null) {
          await ref.read(menuProvider.notifier).updateMeal(result.savedMeal!);
          if (!context.mounted) return;
          showAppFeedback(
            context,
            strings.mealSavedFeedback(result.savedMeal!.name),
            isSuccess: true,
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
  final ValueChanged<bool> onToggleAvailable;
  final VoidCallback onEdit;

  const _MenuMealCard({
    required this.meal,
    required this.inventory,
    required this.strings,
    required this.onToggleAvailable,
    required this.onEdit,
  });

  Color _categoryTileColor(MealCategory category) {
    return switch (category) {
      MealCategory.silog => AppTheme.silogTileBg,
      MealCategory.noodles => AppTheme.drinksTileBg,
      MealCategory.riceMeals => AppTheme.ulamTileBg,
      MealCategory.extras => AppTheme.extrasTileBg,
    };
  }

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

    final isAvailable = !meal.isManuallyOutOfStock;

    final fallbackTile = Container(
      color: _categoryTileColor(meal.category),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: Text(
        meal.name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppTheme.ink,
        ),
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: _categoryTileColor(meal.category),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: AppTheme.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: meal.photoPath != null
                      ? MealPhotoWidget(
                          path: meal.photoPath!,
                          fallback: fallbackTile,
                        )
                      : fallbackTile,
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
                        '${meal.category.label} · ${formatPeso(meal.price)}',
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
              spacing: AppTheme.spacingSm,
              runSpacing: AppTheme.spacingXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Labeled Availability Switch (>= 56dp tall)
                InkWell(
                  onTap: () => onToggleAvailable(!isAvailable),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppTheme.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isAvailable
                          ? AppTheme.successLight
                          : AppTheme.dangerLight,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(
                        color: isAvailable ? AppTheme.success : AppTheme.danger,
                        width: AppTheme.borderWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: isAvailable,
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppTheme.success,
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: AppTheme.danger,
                          onChanged: onToggleAvailable,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isAvailable
                                ? strings.availableLabel
                                : strings.soldOutLabel,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isAvailable
                                  ? AppTheme.success
                                  : AppTheme.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                LabeledActionButton(
                  label: strings.editButton,
                  icon: Icons.edit_outlined,
                  variant: ActionButtonVariant.outlined,
                  onPressed: onEdit,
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
