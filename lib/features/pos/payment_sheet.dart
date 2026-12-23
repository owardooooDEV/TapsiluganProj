import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/order.dart';
import '../settings/gcash_qr_settings_screen.dart';

/// Returned by [PaymentSheet.show] when staff confirms a payment.
class PaymentResult {
  final PaymentMethod method;
  final double amountReceived;
  final double changeGiven;
  final String? gcashReference;

  const PaymentResult({
    required this.method,
    required this.amountReceived,
    required this.changeGiven,
    this.gcashReference,
  });
}

/// Modal sheet for confirming order payment (Cash or GCash).
/// Cash keeps the number pad and change calculator.
/// GCash hides the number pad and records exact amount with optional ref digits.
class PaymentSheet extends ConsumerStatefulWidget {
  final double totalAmount;
  final String? title;

  const PaymentSheet({
    super.key,
    required this.totalAmount,
    this.title,
  });

  /// Returns a [PaymentResult], or `null` if the user cancelled.
  static Future<PaymentResult?> show(
    BuildContext context, {
    required double totalAmount,
    String? title,
  }) {
    return showModalBottomSheet<PaymentResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
        side: BorderSide(color: AppTheme.borderStrong, width: 2),
      ),
      builder: (_) => PaymentSheet(
        totalAmount: totalAmount,
        title: title,
      ),
    );
  }

  @override
  ConsumerState<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<PaymentSheet> {
  PaymentMethod _selectedMethod = PaymentMethod.cash;
  String _enteredDigits = '';
  final TextEditingController _gcashRefController = TextEditingController();

  @override
  void dispose() {
    _gcashRefController.dispose();
    super.dispose();
  }

  double get _enteredAmount {
    if (_enteredDigits.isEmpty) return 0;
    return double.tryParse(_enteredDigits) ?? 0;
  }

  bool get _hasEnteredCash => _enteredDigits.isNotEmpty;

  bool get _canConfirmCash {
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
    final formattedTotal = formatPeso(widget.totalAmount);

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
                      widget.title ?? strings.paymentSheetTitle,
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

              // Cash / GCash Selector
              _PaymentMethodSelector(
                selectedMethod: _selectedMethod,
                cashLabel: strings.cashMethod,
                gcashLabel: strings.gcashMethod,
                onSelect: (method) => setState(() => _selectedMethod = method),
              ),
              const SizedBox(height: AppTheme.spacingSm),

              if (_selectedMethod == PaymentMethod.cash) ...[
                // Amount Due & Change Summary Box
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingSm),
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
                        value: formattedTotal,
                        valueColor: AppTheme.primary,
                        valueFontSize: 26,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(),
                      ),
                      _SummaryRow(
                        label: strings.amountReceivedLabel,
                        value: _hasEnteredCash
                            ? formatPeso(_enteredAmount)
                            : formattedTotal,
                        valueColor: AppTheme.ink,
                        valueFontSize: 22,
                      ),
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: strings.changeLabel,
                        value: formatPeso(_change),
                        valueColor: (_hasEnteredCash &&
                                _enteredAmount < widget.totalAmount)
                            ? AppTheme.warning
                            : AppTheme.success,
                        valueFontSize: 38,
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
                const SizedBox(height: AppTheme.spacingMd),

                // Confirm & Save CTA
                LabeledActionButton(
                  label: strings.confirmAndSaveOrder,
                  icon: Icons.check_circle_outline,
                  variant: ActionButtonVariant.success,
                  minHeight: AppTheme.primaryButtonHeight,
                  expand: true,
                  onPressed: _canConfirmCash
                      ? () {
                          final paid = _hasEnteredCash
                              ? _enteredAmount
                              : widget.totalAmount;
                          final change = (paid - widget.totalAmount)
                              .clamp(0.0, double.infinity);
                          Navigator.of(context).pop(
                            PaymentResult(
                              method: PaymentMethod.cash,
                              amountReceived: paid,
                              changeGiven: change,
                            ),
                          );
                        }
                      : null,
                ),
              ] else ...[
                // GCash View (no number pad, exact amount only)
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
                      Text(
                        strings.amountDueLabel,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formattedTotal,
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacingSm),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacingSm),
                        decoration: BoxDecoration(
                          color: AppTheme.warningLight,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(
                            color: AppTheme.warning,
                            width: AppTheme.borderWidth,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              color: AppTheme.warning,
                              size: 26,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                strings.gcashVerifyInstruction(formattedTotal),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacingMd),

                // Optional GCash last 4 digits reference field
                Text(
                  strings.gcashRefLabel,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXs),
                TextField(
                  controller: _gcashRefController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                  decoration: InputDecoration(
                    hintText: strings.gcashRefHint,
                    counterText: '',
                    filled: true,
                    fillColor: AppTheme.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: const BorderSide(
                        color: AppTheme.borderStrong,
                        width: AppTheme.borderWidth,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: const BorderSide(
                        color: AppTheme.borderStrong,
                        width: AppTheme.borderWidth,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: const BorderSide(
                        color: AppTheme.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingSm),

                // Optional Show GCash QR button
                LabeledActionButton(
                  label: strings.showGcashQrButton,
                  icon: Icons.qr_code_2,
                  variant: ActionButtonVariant.outlined,
                  minHeight: AppTheme.minTouchTarget,
                  expand: true,
                  onPressed: () => showGcashQrDialog(context, ref),
                ),
                const SizedBox(height: AppTheme.spacingMd),

                // Confirm GCash Payment CTA
                LabeledActionButton(
                  label: strings.confirmGcashPayment,
                  icon: Icons.check_circle_outline,
                  variant: ActionButtonVariant.success,
                  minHeight: AppTheme.primaryButtonHeight,
                  expand: true,
                  onPressed: () {
                    final rawRef = _gcashRefController.text.trim();
                    Navigator.of(context).pop(
                      PaymentResult(
                        method: PaymentMethod.gcash,
                        amountReceived: widget.totalAmount,
                        changeGiven: 0,
                        gcashReference: rawRef.isEmpty ? null : rawRef,
                      ),
                    );
                  },
                ),
              ],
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

/// Modal dialog for confirming a refund when editing an order lowers its total.
/// Records the chosen method (Cash or GCash).
Future<PaymentMethod?> showRefundMethodDialog(
  BuildContext context, {
  required double refundAmount,
  required AppStrings strings,
}) {
  return showDialog<PaymentMethod>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      PaymentMethod selected = PaymentMethod.cash;
      return StatefulBuilder(
        builder: (context, setState) {
          final formatted = formatPeso(refundAmount);
          return AlertDialog(
            title: Text(strings.refundDialogTitle),
            content: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    decoration: BoxDecoration(
                      color: AppTheme.warningLight,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(
                        color: AppTheme.warning,
                        width: AppTheme.borderWidth,
                      ),
                    ),
                    child: Text(
                      strings.refundDueLabel(formatted),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.warning,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  Text(
                    strings.refundMethodInstruction(formatted),
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  _PaymentMethodSelector(
                    selectedMethod: selected,
                    cashLabel: strings.cashMethod,
                    gcashLabel: strings.gcashMethod,
                    onSelect: (m) => setState(() => selected = m),
                  ),
                ],
              ),
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: LabeledActionButton(
                      label: strings.cancelButton,
                      variant: ActionButtonVariant.outlined,
                      minHeight: AppTheme.primaryButtonHeight,
                      onPressed: () => Navigator.of(dialogContext).pop(null),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                  Expanded(
                    child: LabeledActionButton(
                      label: strings.confirmRefundButton,
                      variant: ActionButtonVariant.warning,
                      minHeight: AppTheme.primaryButtonHeight,
                      onPressed: () =>
                          Navigator.of(dialogContext).pop(selected),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
}

class _PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod selectedMethod;
  final String cashLabel;
  final String gcashLabel;
  final ValueChanged<PaymentMethod> onSelect;

  const _PaymentMethodSelector({
    required this.selectedMethod,
    required this.cashLabel,
    required this.gcashLabel,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: LabeledActionButton(
            label: cashLabel,
            icon: Icons.payments_outlined,
            variant: selectedMethod == PaymentMethod.cash
                ? ActionButtonVariant.primary
                : ActionButtonVariant.outlined,
            minHeight: AppTheme.minTouchTarget,
            onPressed: () => onSelect(PaymentMethod.cash),
          ),
        ),
        const SizedBox(width: AppTheme.spacingSm),
        Expanded(
          child: LabeledActionButton(
            label: gcashLabel,
            icon: Icons.phone_android_outlined,
            variant: selectedMethod == PaymentMethod.gcash
                ? ActionButtonVariant.primary
                : ActionButtonVariant.outlined,
            minHeight: AppTheme.minTouchTarget,
            onPressed: () => onSelect(PaymentMethod.gcash),
          ),
        ),
      ],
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
