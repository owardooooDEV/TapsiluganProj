import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/currency_formatter.dart';
import '../../core/widgets/labeled_action_button.dart';
import '../../data/models/order.dart';
import '../../data/repositories/repository_providers.dart';
import '../orders/order_history_screen.dart';

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final orders = ref.watch(ordersProvider);
    final inventory = ref.watch(inventoryProvider);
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
    final double todayCost =
        todayOrders.fold<double>(0, (sum, o) => sum + o.totalCost);
    final double todayProfit = todaySales - todayCost;

    // Last 7 days (oldest to newest) for simple bar view.
    final last7Days = List.generate(7, (i) {
      return todayKey.subtract(Duration(days: 6 - i));
    });
    final max7DaySales = last7Days.fold<double>(1, (maxVal, day) {
      final daySales = (byDay[day] ?? const [])
          .fold<double>(0, (sum, o) => sum + o.totalAmount);
      return daySales > maxVal ? daySales : maxVal;
    });

    final sortedDays = byDay.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.summaryTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spacingSm),
            child: LabeledActionButton(
              label: strings.viewPastOrdersButton,
              icon: Icons.history,
              variant: ActionButtonVariant.outlined,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const OrderHistoryScreen(),
                  ),
                );
              },
            ),
          ),
        ],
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.todaysSummaryTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      strings.ordersCountLabel(todayOrders.length),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkMuted,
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
                const SizedBox(height: 10),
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
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Simple 7-day readable bar list
          Text(
            strings.last7DaysTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppTheme.border, width: 1.5),
            ),
            child: Column(
              children: [
                for (final day in last7Days) ...[
                  _SimpleSalesBarRow(
                    dayLabel: formatDayLabel(day, now, strings),
                    sales: (byDay[day] ?? const [])
                        .fold<double>(0, (sum, o) => sum + o.totalAmount),
                    maxSales: max7DaySales,
                  ),
                  if (day != last7Days.last) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Past Days List (Plain language, tap to view orders)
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
        Text(
          label,
          style: TextStyle(
            fontSize: isHighlight ? 22 : 19,
            fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w600,
            color: AppTheme.ink,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 30 : 22,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _SimpleSalesBarRow extends StatelessWidget {
  final String dayLabel;
  final double sales;
  final double maxSales;

  const _SimpleSalesBarRow({
    required this.dayLabel,
    required this.sales,
    required this.maxSales,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = maxSales > 0 ? (sales / maxSales).clamp(0.0, 1.0) : 0.0;

    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(
            dayLabel,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 18,
              backgroundColor: AppTheme.surfaceMuted,
              color: AppTheme.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: Text(
            formatPeso(sales),
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ],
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
                      '${strings.salesLabel}: ${formatPeso(sales)} • ${strings.profitLabel}: ${formatPeso(profit)}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.success,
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
