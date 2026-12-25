import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../core/widgets/meal_photo_widget.dart';
import '../../data/models/inventory_item.dart';
import '../../data/models/meal.dart';
import '../../data/repositories/repository_providers.dart';
import '../../data/repositories/supabase_storage_service.dart';

/// Preset photos available in assets/images/menu/.
const List<String> availableMealPhotos = [
  'assets/images/menu/tapsilog.jpg',
  'assets/images/menu/tosilog.jpg',
  'assets/images/menu/longsilog.jpg',
  'assets/images/menu/shanghai_silog.jpg',
  'assets/images/menu/imbosilog.jpg',
  'assets/images/menu/bangsilog.jpg',
  'assets/images/menu/hamsilog.jpg',
  'assets/images/menu/porksilog.jpg',
  'assets/images/menu/chicksilog.jpg',
  'assets/images/menu/cornsilog.jpg',
  'assets/images/menu/hotsilog.jpg',
  'assets/images/menu/footlong_silog.jpg',
  'assets/images/menu/nugget_silog.jpg',
  'assets/images/menu/silog.jpg',
  'assets/images/menu/bihon.jpg',
  'assets/images/menu/canton.jpg',
  'assets/images/menu/miki_bihon.jpg',
  'assets/images/menu/lomi.jpg',
  'assets/images/menu/sizzling_porkchop.jpg',
  'assets/images/menu/sizzling_steak.jpg',
  'assets/images/menu/sizzling_sisig.jpg',
  'assets/images/menu/sizzling_sisig_rice_egg.jpg',
  'assets/images/menu/sizzling_burger.jpg',
  'assets/images/menu/lechon_kawali.jpg',
  'assets/images/menu/nilagang_baka.jpg',
  'assets/images/menu/beef_pares.jpg',
];

class MealFormResult {
  final Meal? savedMeal;
  final bool deleted;

  const MealFormResult({this.savedMeal, this.deleted = false});
}

class MealFormSheet extends ConsumerStatefulWidget {
  final Meal? existingMeal;

  const MealFormSheet({super.key, this.existingMeal});

  static Future<MealFormResult?> show(
    BuildContext context, {
    Meal? existingMeal,
  }) {
    return showModalBottomSheet<MealFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
        side: BorderSide(color: AppTheme.borderStrong, width: 2),
      ),
      builder: (_) => MealFormSheet(existingMeal: existingMeal),
    );
  }

  @override
  ConsumerState<MealFormSheet> createState() => _MealFormSheetState();
}

class _MealFormSheetState extends ConsumerState<MealFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late MealCategory _category;
  String? _photoPath;
  late List<MealIngredient> _ingredients;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final meal = widget.existingMeal;
    _nameController = TextEditingController(text: meal?.name ?? '');
    _priceController = TextEditingController(
      text: meal != null ? meal.price.toStringAsFixed(0) : '',
    );
    _category = meal?.category ?? MealCategory.silog;
    _photoPath = meal?.photoPath;
    _ingredients = List.of(meal?.ingredients ?? const []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        final uploadedUrl = await SupabaseStorageService.uploadImage(
          file,
          folder: 'meals',
        );
        if (mounted) {
          setState(() => _photoPath = uploadedUrl);
        }
      }
    } catch (_) {
      // Ignore if camera/gallery is unavailable on current platform.
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final inventory = ref.watch(inventoryProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEditing = widget.existingMeal != null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppTheme.spacingMd,
          AppTheme.spacingMd,
          AppTheme.spacingMd,
          AppTheme.spacingMd + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? strings.editMealTitle : strings.addMealButton,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  LabeledActionButton(
                    label: strings.cancelButton,
                    icon: Icons.close,
                    variant: ActionButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(null),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),

              // Meal Name
              Text(
                strings.mealNameLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                style: const TextStyle(fontSize: 20),
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'e.g. Tapsilog',
                  filled: true,
                  fillColor: AppTheme.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),

              // Meal Price
              Text(
                strings.mealPriceLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _priceController,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  fontFeatures: AppTheme.tabularFigures,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  prefixText: '₱ ',
                  hintText: '95',
                  filled: true,
                  fillColor: AppTheme.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),

              // Category Selector
              Text(
                strings.mealCategoryLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: AppTheme.spacingXs,
                runSpacing: AppTheme.spacingXs,
                children: [
                  for (final cat in MealCategory.values)
                    ChoiceChip(
                      label: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: Text(
                          cat.label,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _category == cat
                                ? Colors.white
                                : AppTheme.ink,
                          ),
                        ),
                      ),
                      selected: _category == cat,
                      selectedColor: AppTheme.primary,
                      backgroundColor: AppTheme.surfaceMuted,
                      side: BorderSide(
                        color: _category == cat
                            ? AppTheme.primary
                            : AppTheme.borderStrong,
                      ),
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),

              // Photo Picker (Gallery, Camera, or Presets)
              Text(
                strings.mealPhotoLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: AppTheme.spacingXs,
                runSpacing: AppTheme.spacingXs,
                children: [
                  LabeledActionButton(
                    label: strings.pickGalleryButton,
                    icon: Icons.photo_library_outlined,
                    variant: ActionButtonVariant.outlined,
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),
                  LabeledActionButton(
                    label: strings.pickCameraButton,
                    icon: Icons.camera_alt_outlined,
                    variant: ActionButtonVariant.outlined,
                    onPressed: () => _pickImage(ImageSource.camera),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _PhotoChoiceTile(
                      label: strings.noPhotoOption,
                      isSelected: _photoPath == null,
                      onTap: () => setState(() => _photoPath = null),
                    ),
                    if (_photoPath != null &&
                        !availableMealPhotos.contains(_photoPath)) ...[
                      const SizedBox(width: AppTheme.spacingXs),
                      _PhotoChoiceTile(
                        imagePath: _photoPath,
                        isSelected: true,
                        onTap: () {},
                      ),
                    ],
                    for (final path in availableMealPhotos) ...[
                      const SizedBox(width: AppTheme.spacingXs),
                      _PhotoChoiceTile(
                        imagePath: path,
                        isSelected: _photoPath == path,
                        onTap: () => setState(() => _photoPath = path),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),

              // Linked Ingredients
              Wrap(
                spacing: AppTheme.spacingXs,
                runSpacing: AppTheme.spacingXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    strings.linkedIngredientsLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  LabeledActionButton(
                    label: strings.addIngredientButton,
                    icon: Icons.add,
                    variant: ActionButtonVariant.outlined,
                    onPressed: () => _pickIngredient(context, inventory),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_ingredients.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingSm),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < _ingredients.length; i++) ...[
                        if (i > 0) const Divider(),
                        _IngredientRow(
                          ingredient: _ingredients[i],
                          inventory: inventory,
                          onChangeQty: (delta) {
                            setState(() {
                              final next =
                                  _ingredients[i].quantityPerMeal + delta;
                              if (next <= 0) {
                                _ingredients.removeAt(i);
                              } else {
                                _ingredients[i] = _ingredients[i].copyWith(
                                  quantityPerMeal: next,
                                );
                              }
                            });
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: AppTheme.spacingLg),

              // Save Button
              LabeledActionButton(
                label: strings.saveButton,
                icon: Icons.check_circle_outline,
                variant: ActionButtonVariant.success,
                minHeight: AppTheme.primaryButtonHeight,
                expand: true,
                onPressed: () => _submit(strings),
              ),

              // Separated Delete Meal Button (only in Edit mode)
              if (isEditing) ...[
                const SizedBox(height: AppTheme.spacingLg),
                const Divider(),
                const SizedBox(height: AppTheme.spacingMd),
                OutlinedButton(
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context: context,
                      title: strings.removeMealConfirmTitle(
                        widget.existingMeal!.name,
                      ),
                      message: strings.removeMealConfirmBody,
                      yesLabel: strings.yesButton,
                      noLabel: strings.noButton,
                    );
                    if (confirmed && context.mounted) {
                      Navigator.of(context).pop(
                        const MealFormResult(deleted: true),
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(
                      double.infinity,
                      AppTheme.minTouchTarget,
                    ),
                    foregroundColor: AppTheme.danger,
                    side: const BorderSide(
                      color: AppTheme.danger,
                      width: AppTheme.borderWidth,
                    ),
                  ),
                  child: Text(
                    strings.deleteMealButton,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickIngredient(
    BuildContext context,
    List<InventoryItem> inventory,
  ) async {
    final existingIds = _ingredients.map((e) => e.inventoryItemId).toSet();
    final available =
        inventory.where((i) => !existingIds.contains(i.id)).toList();

    if (available.isEmpty) return;

    final selected = await showDialog<InventoryItem>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(ref.read(appStringsProvider).addIngredientButton),
          content: SizedBox(
            width: 360,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: available.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, index) {
                final item = available[index];
                return ListTile(
                  minVerticalPadding: 14,
                  title: Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Unit: ${item.unit.label}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  onTap: () => Navigator.of(dialogContext).pop(item),
                );
              },
            ),
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _ingredients.add(
          MealIngredient(inventoryItemId: selected.id, quantityPerMeal: 1),
        );
      });
    }
  }

  void _submit(AppStrings strings) {
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    if (name.isEmpty || price == null || price <= 0) {
      showAppFeedback(context, strings.invalidMealInput, isWarning: true);
      return;
    }

    final existing = widget.existingMeal;
    final meal = Meal(
      id: existing?.id ?? 'meal_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      price: price,
      category: _category,
      photoPath: _photoPath,
      isManuallyOutOfStock: existing?.isManuallyOutOfStock ?? false,
      ingredients: _ingredients,
    );
    Navigator.of(context).pop(MealFormResult(savedMeal: meal));
  }
}

class _PhotoChoiceTile extends StatelessWidget {
  final String? imagePath;
  final String? label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PhotoChoiceTile({
    this.imagePath,
    this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          color: AppTheme.surfaceMuted,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.borderStrong,
            width: isSelected ? 3 : AppTheme.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: imagePath != null
            ? MealPhotoWidget(
                path: imagePath!,
                fallback: const Icon(
                  Icons.restaurant_outlined,
                  size: 32,
                  color: AppTheme.inkMuted,
                ),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    label ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final MealIngredient ingredient;
  final List<InventoryItem> inventory;
  final ValueChanged<double> onChangeQty;

  const _IngredientRow({
    required this.ingredient,
    required this.inventory,
    required this.onChangeQty,
  });

  @override
  Widget build(BuildContext context) {
    final item = inventory
        .where((i) => i.id == ingredient.inventoryItemId)
        .firstOrNull;
    final itemName = item?.name ?? ingredient.inventoryItemId;
    final unit = item?.unit.label ?? '';
    final qty = ingredient.quantityPerMeal;
    final qtyText =
        (qty - qty.roundToDouble()).abs() < 0.01
            ? qty.round().toString()
            : qty.toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$itemName ($qtyText $unit)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          OutlinedButton(
            onPressed: () => onChangeQty(-1),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(56, 56),
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.remove, size: 26),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => onChangeQty(1),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(56, 56),
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.add, size: 26),
          ),
        ],
      ),
    );
  }
}
