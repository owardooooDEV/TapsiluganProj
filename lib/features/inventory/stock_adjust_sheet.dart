import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/inventory_item.dart';

class StockAdjustResult {
  final double delta;
  final String? reason;

  const StockAdjustResult({required this.delta, this.reason});
}

class StockAdjustSheet extends ConsumerStatefulWidget {
  final InventoryItem item;
  final bool isAdding;

  const StockAdjustSheet({
    super.key,
    required this.item,
    required this.isAdding,
  });

  static Future<StockAdjustResult?> show(
    BuildContext context, {
    required InventoryItem item,
    required bool isAdding,
  }) {
    return showModalBottomSheet<StockAdjustResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
        side: BorderSide(color: AppTheme.borderStrong, width: 2),
      ),
      builder: (_) => StockAdjustSheet(item: item, isAdding: isAdding),
    );
  }

  @override
  ConsumerState<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends ConsumerState<StockAdjustSheet> {
  String _digits = '1';
  String? _selectedReason;

  double get _amount => double.tryParse(_digits) ?? 0;

  void _appendDigit(String d) {
    if (_digits.length >= 5) return;
    setState(() {
      if (_digits == '0') {
        _digits = d;
      } else {
        _digits += d;
      }
    });
  }

  void _setQuickAmount(int value) {
    setState(() => _digits = value.toString());
  }

  void _backspace() {
    setState(() {
      if (_digits.length <= 1) {
        _digits = '0';
      } else {
        _digits = _digits.substring(0, _digits.length - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final reasons = widget.isAdding
        ? const <String>[]
        : [
            strings.reasonSpoiled,
            strings.reasonStaffMeal,
            strings.reasonOther,
          ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.isAdding ? strings.addStockButton : strings.reduceStockButton}: ${widget.item.name}',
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
              const SizedBox(height: AppTheme.spacingSm),

              // Current & Amount Display
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: AppTheme.borderStrong),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${strings.adjustAmountLabel} (${widget.item.unit.label})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${widget.isAdding ? '+' : '-'}$_digits',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: widget.isAdding
                            ? AppTheme.success
                            : AppTheme.primary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingSm),

              // Quick amounts
              Wrap(
                spacing: AppTheme.spacingXs,
                runSpacing: AppTheme.spacingXs,
                children: [
                  for (final q in const [1, 5, 10, 20, 50])
                    OutlinedButton(
                      onPressed: () => _setQuickAmount(q),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(72, AppTheme.minTouchTarget),
                      ),
                      child: Text(
                        '${widget.isAdding ? '+' : '-'}$q',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingSm),

              // Number pad
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ]) ...[
                Row(
                  children: [
                    for (int i = 0; i < row.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppTheme.spacingXs),
                      Expanded(
                        child: _NumKey(
                          label: row[i],
                          onTap: () => _appendDigit(row[i]),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppTheme.spacingXs),
              ],
              Row(
                children: [
                  Expanded(
                    child: _NumKey(
                      label: strings.clearAmountButton,
                      onTap: () => setState(() => _digits = '0'),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingXs),
                  Expanded(
                    child: _NumKey(
                      label: '0',
                      onTap: () => _appendDigit('0'),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingXs),
                  Expanded(
                    child: _NumKey(
                      label: strings.backspaceButton,
                      onTap: _backspace,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),

              // Optional reason (for Reduce)
              if (reasons.isNotEmpty) ...[
                Text(
                  strings.adjustReasonLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: AppTheme.spacingXs,
                  runSpacing: AppTheme.spacingXs,
                  children: [
                    for (final reason in reasons)
                      ChoiceChip(
                        label: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Text(
                            reason,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: _selectedReason == reason
                                  ? Colors.white
                                  : AppTheme.ink,
                            ),
                          ),
                        ),
                        selected: _selectedReason == reason,
                        selectedColor: AppTheme.secondary,
                        backgroundColor: AppTheme.surfaceMuted,
                        onSelected: (selected) {
                          setState(() {
                            _selectedReason = selected ? reason : null;
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingMd),
              ],

              LabeledActionButton(
                label: strings.confirmButton,
                icon: Icons.check_circle_outline,
                variant: widget.isAdding
                    ? ActionButtonVariant.success
                    : ActionButtonVariant.primary,
                minHeight: AppTheme.primaryButtonHeight,
                expand: true,
                onPressed: _amount <= 0
                    ? null
                    : () {
                        final delta = widget.isAdding ? _amount : -_amount;
                        Navigator.of(context).pop(
                          StockAdjustResult(
                            delta: delta,
                            reason: _selectedReason,
                          ),
                        );
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NumKey({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: const BorderSide(color: AppTheme.borderStrong, width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Container(
          height: AppTheme.minTouchTarget,
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ),
    );
  }
}
