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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingSm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Category icon badge + Cart quantity or Out-of-Stock badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isOutOfStock
                          ? AppTheme.border
                          : AppTheme.secondaryLight,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: Icon(
                      meal.category.icon,
                      size: 28,
                      color: isOutOfStock
                          ? AppTheme.inkMuted
                          : AppTheme.secondary,
                    ),
                  ),
                  const Spacer(),
                  if (isOutOfStock)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.dangerLight,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(color: AppTheme.danger, width: 1),
                      ),
                      child: Text(
                        outOfStockLabel,
                        style: const TextStyle(
                          color: AppTheme.danger,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else if (hasCartQty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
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
                ],
              ),
              const SizedBox(height: AppTheme.spacingSm),

              // Meal Name
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: isOutOfStock ? AppTheme.inkMuted : AppTheme.ink,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Price in ₱
              Text(
                formatPeso(meal.price),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isOutOfStock ? AppTheme.inkMuted : AppTheme.primary,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
