import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/order.dart';
import '../../data/repositories/repository_providers.dart';
import '../orders/order_history_screen.dart';
import 'cash_count_sheet.dart';
import '../settings/gcash_qr_settings_screen.dart';

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final orders = ref.watch(ordersProvider);
    final inventory = ref.watch(inventoryProvider);
    final qrPath = ref.watch(gcashQrPathProvider);
    final now = DateTime.now();
    final todayKey = DateTime(now.year, now.month, now.day);

    final hasMissingCost = inventory.any((i) => i.costPerUnit == null);

    // Group orders by calendar day.
    final Map<DateTime, List<CompletedOrder>> byDay = {};
    for (final order in orders) {
      final key = DateTime(
        order.createdAt.year,
        order.createdAt.month,
        order.createdAt.day,
      );
      byDay.putIfAbsent(key, () => []).add(order);
    }

    final todayOrders = byDay[todayKey] ?? const [];
    final double todaySales =
        todayOrders.fold<double>(0, (sum, o) => sum + o.totalAmount);
    final double todayCash =
        todayOrders.fold<double>(0, (sum, o) => sum + o.cashPaid);
    final double todayGcash =
        todayOrders.fold<double>(0, (sum, o) => sum + o.gcashPaid);
    final double todayCost =
        todayOrders.fold<double>(0, (sum, o) => sum + o.totalCost);
    final double todayProfit = todaySales - todayCost;

    // Last 7 days (newest to oldest) for readable daily breakdown.
    final last7Days = List.generate(7, (i) {
      return todayKey.subtract(Duration(days: i));
    });

    final sortedDays = byDay.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.summaryTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        children: [
          // Today's Profit Card
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppTheme.borderStrong, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      strings.todaysSummaryTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      strings.ordersCountLabel(todayOrders.length),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingMd),
                _MetricRow(
                  label: strings.salesLabel,
                  value: formatPeso(todaySales),
                  color: AppTheme.ink,
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Column(
                    children: [
                      _SubMetricRow(
                        label: strings.cashMethod,
                        value: formatPeso(todayCash),
                      ),
                      const SizedBox(height: 4),
                      _SubMetricRow(
                        label: strings.gcashMethod,
                        value: formatPeso(todayGcash),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _MetricRow(
                  label: strings.costLabel,
                  value: formatPeso(todayCost),
                  color: AppTheme.inkMuted,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                _MetricRow(
                  label: strings.profitLabel,
                  value: formatPeso(todayProfit),
                  color: todayProfit >= 0 ? AppTheme.success : AppTheme.danger,
                  isHighlight: true,
                ),
                if (hasMissingCost) ...[
                  const SizedBox(height: 10),
                  Text(
                    strings.costFallbackNote,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppTheme.inkMuted,
                    ),
                  ),
                ],
                const SizedBox(height: AppTheme.spacingMd),
                LabeledActionButton(
                  label: strings.viewPastOrdersButton,
                  icon: Icons.history,
                  variant: ActionButtonVariant.outlined,
                  expand: true,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OrderHistoryScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacingXs),
                LabeledActionButton(
                  label: 'End-of-Day Cash Count',
                  icon: Icons.payments_outlined,
                  variant: ActionButtonVariant.secondary,
                  expand: true,
                  onPressed: () => CashCountSheet.show(
                    context,
                    expectedCash: todayCash,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Last 7 Days List (plain text rows with Cash / GCash split)
          Text(
            strings.last7DaysTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppTheme.border, width: 1.5),
            ),
            child: Column(
              children: [
                for (int i = 0; i < last7Days.length; i++) ...[
                  if (i > 0) const Divider(),
                  _SevenDayRow(
                    dayLabel: formatDayLabel(last7Days[i], now, strings),
                    orders: byDay[last7Days[i]] ?? const [],
                    strings: strings,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              OrderHistoryScreen(initialDay: last7Days[i]),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Past Days List (Tap to view orders)
          Text(
            strings.pastDaysTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSm),
          for (final day in sortedDays) ...[
            _PastDayCard(
              dayLabel: formatDayLabel(day, now, strings),
              orders: byDay[day]!,
              strings: strings,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => OrderHistoryScreen(initialDay: day),
                  ),
                );
              },
            ),
            const SizedBox(height: AppTheme.spacingSm),
          ],
          const SizedBox(height: AppTheme.spacingMd),

          // Simple optional GCash QR Settings link
          Card(
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GcashQrSettingsScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppTheme.minTouchTarget,
                ),
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                child: Row(
                  children: [
                    const Icon(
                      Icons.qr_code_2,
                      size: 30,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: AppTheme.spacingSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${strings.settingsTitle} · ${strings.gcashQrSettingsTitle}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            qrPath == null
                                ? strings.gcashQrEmptyNote
                                : strings.replaceGcashQrButton,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 28,
                      color: AppTheme.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isHighlight;

  const _MetricRow({
    required this.label,
    required this.value,
    required this.color,
    this.isHighlight = false,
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
              fontSize: isHighlight ? 22 : 19,
              fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w600,
              color: AppTheme.ink,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 30 : 22,
            fontWeight: FontWeight.w800,
            color: color,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _SubMetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _SubMetricRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.inkMuted,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppTheme.inkMuted,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _SevenDayRow extends StatelessWidget {
  final String dayLabel;
  final List<CompletedOrder> orders;
  final AppStrings strings;
  final VoidCallback onTap;

  const _SevenDayRow({
    required this.dayLabel,
    required this.orders,
    required this.strings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sales = orders.fold<double>(0, (sum, o) => sum + o.totalAmount);
    final cash = orders.fold<double>(0, (sum, o) => sum + o.cashPaid);
    final gcash = orders.fold<double>(0, (sum, o) => sum + o.gcashPaid);
    final cost = orders.fold<double>(0, (sum, o) => sum + o.totalCost);
    final profit = sales - cost;

    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppTheme.minTouchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMd,
          vertical: 14,
        ),
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$dayLabel · ${strings.ordersCountLabel(orders.length)} · ${strings.salesLabel} ${formatPeso(sales)} · ${strings.profitLabel} ${formatPeso(profit)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.ink,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${strings.cashMethod} ${formatPeso(cash)} · ${strings.gcashMethod} ${formatPeso(gcash)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.inkMuted,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PastDayCard extends StatelessWidget {
  final String dayLabel;
  final List<CompletedOrder> orders;
  final AppStrings strings;
  final VoidCallback onTap;

  const _PastDayCard({
    required this.dayLabel,
    required this.orders,
    required this.strings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sales = orders.fold<double>(0, (sum, o) => sum + o.totalAmount);
    final cash = orders.fold<double>(0, (sum, o) => sum + o.cashPaid);
    final gcash = orders.fold<double>(0, (sum, o) => sum + o.gcashPaid);
    final cost = orders.fold<double>(0, (sum, o) => sum + o.totalCost);
    final profit = sales - cost;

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
                      '$dayLabel: ${strings.ordersCountLabel(orders.length)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${strings.salesLabel}: ${formatPeso(sales)} · ${strings.profitLabel}: ${formatPeso(profit)}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.success,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${strings.cashMethod} ${formatPeso(cash)} · ${strings.gcashMethod} ${formatPeso(gcash)}',
                      style: const TextStyle(
                        fontSize: 16,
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
