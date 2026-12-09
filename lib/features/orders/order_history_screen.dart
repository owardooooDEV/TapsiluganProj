import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/order.dart';
import '../../data/repositories/repository_providers.dart';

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

    if (_selectedDay != null) {
      final dayOrders = grouped[_selectedDay!] ?? const [];
      final dayTitle = formatDayLabel(_selectedDay!, now, strings);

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
          title: Text('$dayTitle (${strings.ordersCountLabel(dayOrders.length)})'),
        ),
        body: dayOrders.isEmpty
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
                    onTap: () => _showOrderReceipt(context, order, strings),
                  );
                },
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
    AppStrings strings,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            '${strings.orderDetailsTitle} • ${formatTime(order.createdAt)}',
          ),
          content: SizedBox(
            width: 360,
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
                if (order.amountReceived != null) ...[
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
                if (order.changeGiven != null) ...[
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
              ],
            ),
          ),
          actions: [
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
}

class _OrderTile extends StatelessWidget {
  final CompletedOrder order;
  final AppStrings strings;
  final VoidCallback onTap;

  const _OrderTile({
    required this.order,
    required this.strings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final summary =
        order.items.map((i) => '${i.quantity}× ${i.mealName}').join(', ');

    return Card(
      child: InkWell(
        onTap: onTap,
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
                      formatTime(order.createdAt),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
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
        ),
      ),
    );
  }
}
