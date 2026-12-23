import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/labeled_action_button.dart';

/// Modal sheet for confirming order completion and optionally calculating
/// cash received & change using large, easy-to-tap buttons.
class PaymentSheet extends ConsumerStatefulWidget {
  final double totalAmount;

  const PaymentSheet({
    super.key,
    required this.totalAmount,
  });

  /// Returns the cash amount received (or `totalAmount` if Exact / skipped),
  /// or `null` if the user cancelled.
  static Future<double?> show(
    BuildContext context, {
    required double totalAmount,
  }) {
    return showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
        side: BorderSide(color: AppTheme.borderStrong, width: 2),
      ),
      builder: (_) => PaymentSheet(totalAmount: totalAmount),
    );
  }

  @override
  ConsumerState<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<PaymentSheet> {
  String _enteredDigits = '';

  double get _enteredAmount {
    if (_enteredDigits.isEmpty) return 0;
    return double.tryParse(_enteredDigits) ?? 0;
  }

  bool get _hasEnteredCash => _enteredDigits.isNotEmpty;

  bool get _canConfirm {
    if (!_hasEnteredCash) return true; // Allows 1-tap save (exact cash)
    return _enteredAmount >= widget.totalAmount;
  }

  double get _change {
    if (!_hasEnteredCash) return 0;
    return (_enteredAmount - widget.totalAmount).clamp(0, double.infinity);
  }

  void _appendDigit(String digit) {
    if (_enteredDigits.length >= 6) return;
    setState(() {
      if (_enteredDigits == '0') {
        _enteredDigits = digit;
      } else {
        _enteredDigits += digit;
      }
    });
  }

  void _backspace() {
    if (_enteredDigits.isEmpty) return;
    setState(() {
      _enteredDigits = _enteredDigits.substring(0, _enteredDigits.length - 1);
    });
  }

  void _clear() {
    setState(() {
      _enteredDigits = '';
    });
  }

  void _setExactAmount() {
    setState(() {
      _enteredDigits = widget.totalAmount.round().toString();
    });
  }

  void _setQuickBill(int bill) {
    setState(() {
      _enteredDigits = bill.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppTheme.spacingMd,
            AppTheme.spacingMd,
            AppTheme.spacingMd,
            AppTheme.spacingMd + bottomInset,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.paymentSheetTitle,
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

              // Amount Due & Change Summary Box
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(
                    color: AppTheme.borderStrong,
                    width: AppTheme.borderWidth,
                  ),
                ),
                child: Column(
                  children: [
                    _SummaryRow(
                      label: strings.amountDueLabel,
                      value: formatPeso(widget.totalAmount),
                      valueColor: AppTheme.primary,
                      valueFontSize: 26,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(),
                    ),
                    _SummaryRow(
                      label: strings.amountReceivedLabel,
                      value: _hasEnteredCash
                          ? formatPeso(_enteredAmount)
                          : formatPeso(widget.totalAmount),
                      valueColor: AppTheme.ink,
                      valueFontSize: 22,
                    ),
                    const SizedBox(height: 10),
                    _SummaryRow(
                      label: strings.changeLabel,
                      value: formatPeso(_change),
                      valueColor: (_hasEnteredCash &&
                              _enteredAmount < widget.totalAmount)
                          ? AppTheme.warning
                          : AppTheme.success,
                      valueFontSize: 42,
                      labelFontSize: 22,
                    ),
                    if (_hasEnteredCash &&
                        _enteredAmount < widget.totalAmount) ...[
                      const SizedBox(height: 8),
                      Text(
                        strings.insufficientCashHint,
                        style: const TextStyle(
                          color: AppTheme.warning,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingSm),

              // Quick Peso Bills + Exact Amount
              Wrap(
                spacing: AppTheme.spacingXs,
                runSpacing: AppTheme.spacingXs,
                children: [
                  _QuickBillChip(
                    label: strings.exactAmountButton,
                    isHighlighted: true,
                    onTap: _setExactAmount,
                  ),
                  for (final bill in const [100, 200, 500, 1000])
                    _QuickBillChip(
                      label: '₱$bill',
                      onTap: () => _setQuickBill(bill),
                    ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingSm),

              // Large 4x3 Number Pad
              _NumberPad(
                clearLabel: strings.clearAmountButton,
                backspaceLabel: strings.backspaceButton,
                onDigit: _appendDigit,
                onClear: _clear,
                onBackspace: _backspace,
              ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingSm),

              // Confirm & Save CTA (always pinned & visible)
              LabeledActionButton(
                label: strings.confirmAndSaveOrder,
                icon: Icons.check_circle_outline,
                variant: ActionButtonVariant.success,
                minHeight: AppTheme.primaryButtonHeight,
                expand: true,
                onPressed: _canConfirm
                    ? () {
                        final paid = _hasEnteredCash
                            ? _enteredAmount
                            : widget.totalAmount;
                        Navigator.of(context).pop(paid);
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final double valueFontSize;
  final double labelFontSize;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.valueFontSize,
    this.labelFontSize = 19,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: labelFontSize,
              fontWeight: FontWeight.w700,
              color: AppTheme.inkMuted,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: valueFontSize,
            fontWeight: FontWeight.w800,
            color: valueColor,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _QuickBillChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isHighlighted;

  const _QuickBillChip({
    required this.label,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor:
            isHighlighted ? AppTheme.secondaryLight : AppTheme.surface,
        foregroundColor: AppTheme.ink,
        minimumSize: const Size(84, AppTheme.minTouchTarget),
        side: BorderSide(
          color: isHighlighted ? AppTheme.secondary : AppTheme.borderStrong,
          width: AppTheme.borderWidth,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          fontFeatures: AppTheme.tabularFigures,
        ),
      ),
    );
  }
}

class _NumberPad extends StatelessWidget {
  final String clearLabel;
  final String backspaceLabel;
  final ValueChanged<String> onDigit;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  const _NumberPad({
    required this.clearLabel,
    required this.backspaceLabel,
    required this.onDigit,
    required this.onClear,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow(['1', '2', '3']),
        const SizedBox(height: AppTheme.spacingXs),
        _buildRow(['4', '5', '6']),
        const SizedBox(height: AppTheme.spacingXs),
        _buildRow(['7', '8', '9']),
        const SizedBox(height: AppTheme.spacingXs),
        Row(
          children: [
            Expanded(
              child: _PadKey(
                label: clearLabel,
                backgroundColor: AppTheme.dangerLight,
                foregroundColor: AppTheme.danger,
                onTap: onClear,
              ),
            ),
            const SizedBox(width: AppTheme.spacingXs),
            Expanded(
              child: _PadKey(
                label: '0',
                onTap: () => onDigit('0'),
              ),
            ),
            const SizedBox(width: AppTheme.spacingXs),
            Expanded(
              child: _PadKey(
                label: backspaceLabel,
                backgroundColor: AppTheme.surfaceMuted,
                onTap: onBackspace,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(List<String> digits) {
    return Row(
      children: [
        for (int i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: AppTheme.spacingXs),
          Expanded(
            child: _PadKey(
              label: digits[i],
              onTap: () => onDigit(digits[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _PadKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color foregroundColor;

  const _PadKey({
    required this.label,
    required this.onTap,
    this.backgroundColor = AppTheme.surface,
    this.foregroundColor = AppTheme.ink,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: const BorderSide(
          color: AppTheme.borderStrong,
          width: AppTheme.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Container(
          height: AppTheme.minTouchTarget,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: foregroundColor,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ),
    );
  }
}
