import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/inventory_item.dart';

class InventoryFormResult {
  final InventoryItem? savedItem;
  final bool deleted;

  const InventoryFormResult({this.savedItem, this.deleted = false});
}

class InventoryItemFormSheet extends ConsumerStatefulWidget {
  final InventoryItem? existingItem;

  const InventoryItemFormSheet({super.key, this.existingItem});

  static Future<InventoryFormResult?> show(
    BuildContext context, {
    InventoryItem? existingItem,
  }) {
    return showModalBottomSheet<InventoryFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
        side: BorderSide(color: AppTheme.borderStrong, width: 2),
      ),
      builder: (_) => InventoryItemFormSheet(existingItem: existingItem),
    );
  }

  @override
  ConsumerState<InventoryItemFormSheet> createState() =>
      _InventoryItemFormSheetState();
}

class _InventoryItemFormSheetState
    extends ConsumerState<InventoryItemFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _qtyController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _costController;
  late StockUnit _unit;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _qtyController = TextEditingController(
      text: item != null ? _formatNum(item.quantity) : '10',
    );
    _thresholdController = TextEditingController(
      text: item != null ? _formatNum(item.lowStockThreshold) : '5',
    );
    _costController = TextEditingController(
      text: item?.costPerUnit != null ? _formatNum(item!.costPerUnit!) : '',
    );
    _unit = item?.unit ?? StockUnit.pcs;
  }

  String _formatNum(double value) {
    final rounded = value.roundToDouble();
    return (value - rounded).abs() < 0.01
        ? rounded.toInt().toString()
        : value.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _thresholdController.dispose();
    _costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEditing = widget.existingItem != null;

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
                      isEditing
                          ? strings.editInventoryItemTitle
                          : strings.addInventoryItemButton,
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

              Text(
                strings.itemNameLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                style: const TextStyle(fontSize: 20),
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'e.g. Porkchop',
                  filled: true,
                  fillColor: AppTheme.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),

              Text(
                strings.unitLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: AppTheme.spacingXs,
                children: [
                  for (final unit in StockUnit.values)
                    ChoiceChip(
                      label: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: Text(
                          unit.label,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _unit == unit ? Colors.white : AppTheme.ink,
                          ),
                        ),
                      ),
                      selected: _unit == unit,
                      selectedColor: AppTheme.primary,
                      backgroundColor: AppTheme.surfaceMuted,
                      onSelected: (_) => setState(() => _unit = unit),
                    ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.currentQtyLabel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _qtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppTheme.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.lowStockThresholdLabel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _thresholdController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppTheme.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),

              Text(
                strings.costPerUnitLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _costController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  prefixText: '₱ ',
                  hintText: '0',
                  filled: true,
                  fillColor: AppTheme.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingLg),

              LabeledActionButton(
                label: strings.saveButton,
                icon: Icons.check_circle_outline,
                variant: ActionButtonVariant.success,
                minHeight: AppTheme.primaryButtonHeight,
                expand: true,
                onPressed: () => _submit(strings),
              ),

              if (isEditing) ...[
                const SizedBox(height: AppTheme.spacingLg),
                const Divider(),
                const SizedBox(height: AppTheme.spacingMd),
                OutlinedButton(
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context: context,
                      title: strings.removeItemConfirmTitle(
                        widget.existingItem!.name,
                      ),
                      message: strings.removeItemConfirmBody,
                      yesLabel: strings.yesButton,
                      noLabel: strings.noButton,
                    );
                    if (confirmed && context.mounted) {
                      Navigator.of(context).pop(
                        const InventoryFormResult(deleted: true),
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
                    strings.deleteInventoryItemButton,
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

  void _submit(AppStrings strings) {
    final name = _nameController.text.trim();
    final qty = double.tryParse(_qtyController.text.trim());
    final threshold = double.tryParse(_thresholdController.text.trim());
    final cost = double.tryParse(_costController.text.trim());

    if (name.isEmpty || qty == null || qty < 0 || threshold == null) {
      showAppFeedback(
        context,
        strings.invalidInventoryInput,
        isWarning: true,
      );
      return;
    }

    Navigator.of(context).pop(
      InventoryFormResult(
        savedItem: InventoryItem(
          id: widget.existingItem?.id ??
              'inv_${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          quantity: qty,
          unit: _unit,
          lowStockThreshold: threshold,
          costPerUnit: cost,
        ),
      ),
    );
  }
}
