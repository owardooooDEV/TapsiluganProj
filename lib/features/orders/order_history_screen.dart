import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/order.dart';
import '../../data/repositories/repository_providers.dart';
import '../pos/pos_controller.dart';
import '../pos/pos_screen.dart';

bool isSameCalendarDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatDayLabel(DateTime day, DateTime now, AppStrings strings) {
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final target = DateTime(day.year, day.month, day.day);

  if (target == today) return strings.todayLabel;
  if (target == yesterday) return strings.yesterdayLabel;

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[target.month - 1]} ${target.day}';
}

String formatTime(DateTime dt) {
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '$hour12:$minute $period';
}

class OrderHistoryScreen extends ConsumerStatefulWidget {
  final DateTime? initialDay;

  const OrderHistoryScreen({super.key, this.initialDay});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.initialDay;
  }

  void _openEditOrder(CompletedOrder order) {
    ref.read(posControllerProvider.notifier).beginEditing(order);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PosScreen(isEditingRoute: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final orders = ref.watch(ordersProvider);
    final now = DateTime.now();

    // Group orders by calendar day, newest first.
    final Map<DateTime, List<CompletedOrder>> grouped = {};
    for (final order in orders) {
      final key = DateTime(
        order.createdAt.year,
        order.createdAt.month,
        order.createdAt.day,
      );
      grouped.putIfAbsent(key, () => []).add(order);
    }

    final days = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    for (final list in grouped.values) {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    if (_selectedDay != null) {
      final dayOrders = grouped[_selectedDay!] ?? const [];
      final dayTitle = formatDayLabel(_selectedDay!, now, strings);
      final dayCash =
          dayOrders.fold<double>(0, (sum, o) => sum + o.cashPaid);
      final dayGcash =
          dayOrders.fold<double>(0, (sum, o) => sum + o.gcashPaid);
      final isEditableDay = isSameCalendarDay(_selectedDay!, now);

      return Scaffold(
        appBar: AppBar(
          leadingWidth: 112,
          leading: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Center(
              child: LabeledActionButton(
                label: 'Back',
                icon: Icons.arrow_back,
                variant: ActionButtonVariant.outlined,
                onPressed: () {
                  if (widget.initialDay != null && Navigator.canPop(context)) {
                    Navigator.of(context).pop();
                  } else {
                    setState(() => _selectedDay = null);
                  }
                },
              ),
            ),
          ),
          title:
              Text('$dayTitle (${strings.ordersCountLabel(dayOrders.length)})'),
        ),
        body: Column(
          children: [
            // Day header with Cash & GCash totals
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: AppTheme.spacingSm,
              ),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceMuted,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.border,
                    width: AppTheme.borderWidth,
                  ),
                ),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${strings.cashMethod} ${formatPeso(dayCash)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.ink,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  Text(
                    '${strings.gcashMethod} ${formatPeso(dayGcash)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: dayOrders.isEmpty
                  ? Center(
                      child: Text(
                        strings.noOrdersYet,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppTheme.spacingMd),
                      itemCount: dayOrders.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppTheme.spacingSm),
                      itemBuilder: (context, index) {
                        final order = dayOrders[index];
                        return _OrderTile(
                          order: order,
                          strings: strings,
                          canEdit: isEditableDay,
                          onTap: () => _showOrderReceipt(
                            context,
                            order,
                            strings,
                            canEdit: isEditableDay,
                          ),
                          onEdit: () => _openEditOrder(order),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(strings.orderHistoryTitle)),
      body: days.isEmpty
          ? Center(
              child: Text(
                strings.noOrdersYet,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              itemCount: days.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppTheme.spacingSm),
              itemBuilder: (context, index) {
                final day = days[index];
                final dayOrders = grouped[day]!;
                final dayLabel = formatDayLabel(day, now, strings);
                final dayTotal = dayOrders.fold<double>(
                  0,
                  (sum, o) => sum + o.totalAmount,
                );
                final dayCash =
                    dayOrders.fold<double>(0, (sum, o) => sum + o.cashPaid);
                final dayGcash =
                    dayOrders.fold<double>(0, (sum, o) => sum + o.gcashPaid);

                return Card(
                  child: InkWell(
                    onTap: () => setState(() => _selectedDay = day),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingMd),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$dayLabel: ${strings.ordersCountLabel(dayOrders.length)}',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Total Sales: ${formatPeso(dayTotal)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${strings.cashMethod} ${formatPeso(dayCash)} · ${strings.gcashMethod} ${formatPeso(dayGcash)}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.inkMuted,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 32,
                            color: AppTheme.inkMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showOrderReceipt(
    BuildContext context,
    CompletedOrder order,
    AppStrings strings, {
    required bool canEdit,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Order #${order.displayNumber} • ${order.orderType.label} • ${formatTime(order.createdAt)}',
          ),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final item in order.items) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity}× ${item.mealName}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          formatPeso(item.lineTotal),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  const Divider(),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        strings.totalLabel,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        formatPeso(order.totalAmount),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ],
                  ),
                  if (order.amountReceived != null &&
                      order.paymentMethod == PaymentMethod.cash) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(strings.paidLabel),
                        Text(
                          formatPeso(order.amountReceived!),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (order.changeGiven != null && order.changeGiven! > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(strings.changeLabel),
                        Text(
                          formatPeso(order.changeGiven!),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.success,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Payments Breakdown
                  const SizedBox(height: AppTheme.spacingSm),
                  const Divider(),
                  const SizedBox(height: AppTheme.spacingXs),
                  Text(
                    strings.paymentsSectionTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final payment in order.payments) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _formatPaymentLabel(payment, strings),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: payment.isRefund
                                  ? AppTheme.warning
                                  : AppTheme.inkMuted,
                            ),
                          ),
                        ),
                        Text(
                          payment.isRefund
                              ? '-${formatPeso(payment.amount.abs())}'
                              : formatPeso(payment.amount),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: payment.isRefund
                                ? AppTheme.warning
                                : AppTheme.ink,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],

                  // Edit History Log
                  if (order.editLog.isNotEmpty) ...[
                    const SizedBox(height: AppTheme.spacingSm),
                    const Divider(),
                    const SizedBox(height: AppTheme.spacingXs),
                    Text(
                      strings.historySectionTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final entry in order.editLog) ...[
                      Text(
                        '${entry.description} · ${formatTime(entry.timestamp)}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ],

                  if (!canEdit) ...[
                    const SizedBox(height: AppTheme.spacingSm),
                    Text(
                      strings.cantEditPastDays,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            if (canEdit) ...[
              Row(
                children: [
                  Expanded(
                    child: LabeledActionButton(
                      label: strings.closeButton,
                      variant: ActionButtonVariant.outlined,
                      minHeight: AppTheme.minTouchTarget,
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                  Expanded(
                    child: LabeledActionButton(
                      label: strings.editOrderButton,
                      icon: Icons.edit_outlined,
                      variant: ActionButtonVariant.primary,
                      minHeight: AppTheme.minTouchTarget,
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        _openEditOrder(order);
                      },
                    ),
                  ),
                ],
              ),
            ] else
              LabeledActionButton(
                label: strings.closeButton,
                variant: ActionButtonVariant.primary,
                expand: true,
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
          ],
        );
      },
    );
  }

  String _formatPaymentLabel(OrderPayment payment, AppStrings strings) {
    final prefix = payment.isRefund ? '${strings.refundLabel} · ' : '';
    final refSuffix =
        (payment.gcashReference?.isNotEmpty ?? false)
            ? ' (Ref #${payment.gcashReference})'
            : '';
    return '$prefix${payment.method.label}$refSuffix · ${formatTime(payment.timestamp)}';
  }
}

class _OrderTile extends StatelessWidget {
  final CompletedOrder order;
  final AppStrings strings;
  final bool canEdit;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const _OrderTile({
    required this.order,
    required this.strings,
    required this.canEdit,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final summary =
        order.items.map((i) => '${i.quantity}× ${i.mealName}').join(', ');
    final methods = order.paymentMethodsUsed;
    final ref = order.gcashReference;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Order #${order.displayNumber} · ${formatTime(order.createdAt)}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceMuted,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: AppTheme.borderStrong,
                                  width: 1.2,
                                ),
                              ),
                              child: Text(
                                order.orderType.label,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.ink,
                                ),
                              ),
                            ),
                            for (final method in methods)
                              _MethodTag(
                                label: method.label,
                                isGcash: method == PaymentMethod.gcash,
                              ),
                            if (ref != null && ref.isNotEmpty)
                              Text(
                                'Ref #$ref',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.inkMuted,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            if (order.isEdited)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.warningLight,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppTheme.warning,
                                    width: 1.2,
                                  ),
                                ),
                                child: Text(
                                  strings.editedBadge,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.warning,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            color: AppTheme.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatPeso(order.totalAmount),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right,
                        size: 28,
                        color: AppTheme.inkMuted,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingSm),
              if (canEdit)
                LabeledActionButton(
                  label: strings.editOrderButton,
                  icon: Icons.edit_outlined,
                  variant: ActionButtonVariant.outlined,
                  minHeight: AppTheme.minTouchTarget,
                  expand: true,
                  onPressed: onEdit,
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Text(
                    strings.cantEditPastDays,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.inkMuted,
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

class _MethodTag extends StatelessWidget {
  final String label;
  final bool isGcash;

  const _MethodTag({
    required this.label,
    required this.isGcash,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isGcash ? AppTheme.primaryLight : AppTheme.secondaryLight,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isGcash ? AppTheme.primary : AppTheme.secondary,
          width: 1.2,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: isGcash ? AppTheme.primary : AppTheme.secondary,
        ),
      ),
    );
  }
}
