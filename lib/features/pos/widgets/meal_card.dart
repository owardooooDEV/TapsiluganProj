import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/currency_formatter.dart';
import '../../../core/widgets/meal_photo_widget.dart';
import '../../../data/models/meal.dart';

class MealCard extends StatelessWidget {
  final Meal meal;
  final int quantityInCart;
  final bool isOutOfStock;
  final String outOfStockLabel;
  final VoidCallback onTap;

  const MealCard({
    super.key,
    required this.meal,
    required this.quantityInCart,
    required this.isOutOfStock,
    required this.outOfStockLabel,
    required this.onTap,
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
    final bool hasCartQty = quantityInCart > 0;
    final Color borderColor = isOutOfStock
        ? AppTheme.border
        : hasCartQty
            ? AppTheme.primary
            : AppTheme.borderStrong;

    final plainTextTile = Container(
      color: _categoryTileColor(meal.category),
      padding: const EdgeInsets.all(AppTheme.spacingSm),
      alignment: Alignment.center,
      child: Text(
        meal.name,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppTheme.ink,
          height: 1.15,
        ),
      ),
    );

    return Opacity(
      opacity: isOutOfStock ? 0.55 : 1.0,
      child: Material(
        color: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          side: BorderSide(
            color: borderColor,
            width: hasCartQty ? 2.5 : AppTheme.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top visual area: square-friendly photo OR flat category-colored text tile
              Expanded(
                flex: 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (meal.photoPath != null && meal.photoPath!.isNotEmpty)
                      MealPhotoWidget(
                        path: meal.photoPath!,
                        fallback: plainTextTile,
                      )
                    else
                      plainTextTile,

                    if (isOutOfStock)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.dangerLight,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSm),
                            border: Border.all(
                              color: AppTheme.danger,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            outOfStockLabel,
                            style: const TextStyle(
                              color: AppTheme.danger,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      )
                    else if (hasCartQty)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSm),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Text(
                            '×$quantityInCart',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Bottom Meal Name & Price (allows 2-line names, >= 16sp)
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingSm,
                    vertical: 8,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppTheme.border, width: 1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          meal.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.ink,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatPeso(meal.price),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
