import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/currency_formatter.dart';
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

  @override
  Widget build(BuildContext context) {
    final bool hasCartQty = quantityInCart > 0;
    final Color borderColor = isOutOfStock
        ? AppTheme.border
        : hasCartQty
            ? AppTheme.primary
            : AppTheme.borderStrong;

    return Material(
      color: isOutOfStock ? AppTheme.surfaceMuted : AppTheme.surface,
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
            // Top Photo / Category Visual Banner
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (meal.photoPath != null)
                    ColorFiltered(
                      colorFilter: isOutOfStock
                          ? const ColorFilter.mode(
                              Color(0x99FAF7F2),
                              BlendMode.lighten,
                            )
                          : const ColorFilter.mode(
                              Colors.transparent,
                              BlendMode.srcOver,
                            ),
                      child: Image.asset(
                        meal.photoPath!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _CategoryFallbackBanner(
                          meal: meal,
                          isOutOfStock: isOutOfStock,
                        ),
                      ),
                    )
                  else
                    _CategoryFallbackBanner(
                      meal: meal,
                      isOutOfStock: isOutOfStock,
                    ),

                  // Status / Cart Quantity Badge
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
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: AppTheme.danger, width: 1.5),
                        ),
                        child: Text(
                          outOfStockLabel,
                          style: const TextStyle(
                            color: AppTheme.danger,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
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
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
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

            // Bottom Meal Name & Price
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacingSm,
                  vertical: 10,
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
                    Expanded(
                      child: Text(
                        meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: isOutOfStock ? AppTheme.inkMuted : AppTheme.ink,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatPeso(meal.price),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color:
                            isOutOfStock ? AppTheme.inkMuted : AppTheme.primary,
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
    );
  }
}

class _CategoryFallbackBanner extends StatelessWidget {
  final Meal meal;
  final bool isOutOfStock;

  const _CategoryFallbackBanner({
    required this.meal,
    required this.isOutOfStock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isOutOfStock ? AppTheme.border : AppTheme.secondaryLight,
      alignment: Alignment.center,
      child: Icon(
        meal.category.icon,
        size: 46,
        color: isOutOfStock ? AppTheme.inkMuted : AppTheme.secondary,
      ),
    );
  }
}
