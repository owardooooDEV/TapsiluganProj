import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/inventory_transaction.dart';
import '../../data/repositories/repository_providers.dart';

enum _StockLogFilter { all, orders, manual }

class InventoryTransactionsScreen extends ConsumerStatefulWidget {
  const InventoryTransactionsScreen({super.key});

  @override
  ConsumerState<InventoryTransactionsScreen> createState() =>
      _InventoryTransactionsScreenState();
}

class _InventoryTransactionsScreenState
    extends ConsumerState<InventoryTransactionsScreen> {
  _StockLogFilter _filter = _StockLogFilter.all;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final allTransactions = ref.watch(inventoryTransactionsProvider);

    final filtered = switch (_filter) {
      _StockLogFilter.all => allTransactions,
      _StockLogFilter.orders => allTransactions
          .where((t) => t.type == InventoryTransactionType.orderDeduction)
          .toList(),
      _StockLogFilter.manual => allTransactions
          .where((t) => t.type == InventoryTransactionType.manualAdjustment)
          .toList(),
    };

    final grouped = _groupByDate(filtered, strings);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.stockLogTitle),
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingMd,
              AppTheme.spacingSm,
              AppTheme.spacingMd,
              AppTheme.spacingSm,
            ),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.border,
                  width: 1,
                ),
              ),
            ),
            child: Wrap(
              spacing: AppTheme.spacingXs,
              runSpacing: AppTheme.spacingXs,
              children: [
                _FilterChipButton(
                  label: strings.stockLogFilterAll,
                  isSelected: _filter == _StockLogFilter.all,
                  onTap: () => setState(() => _filter = _StockLogFilter.all),
                ),
                _FilterChipButton(
                  label: strings.stockLogFilterOrders,
                  isSelected: _filter == _StockLogFilter.orders,
                  onTap: () =>
                      setState(() => _filter = _StockLogFilter.orders),
                ),
                _FilterChipButton(
                  label: strings.stockLogFilterManual,
                  isSelected: _filter == _StockLogFilter.manual,
                  onTap: () =>
                      setState(() => _filter = _StockLogFilter.manual),
                ),
              ],
            ),
          ),

          // Transactions list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingLg),
                      child: Text(
                        strings.noStockTransactionsYet,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.inkMuted,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    itemCount: grouped.length,
                    itemBuilder: (context, sectionIndex) {
                      final section = grouped[sectionIndex];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              top: sectionIndex == 0 ? 0 : AppTheme.spacingMd,
                              bottom: AppTheme.spacingXs,
                            ),
                            child: Text(
                              section.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppTheme.inkMuted),
                            ),
                          ),
                          for (final tx in section.items) ...[
                            _TransactionCard(tx: tx),
                            const SizedBox(height: AppTheme.spacingSm),
                          ],
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  List<_DateSection> _groupByDate(
    List<InventoryTransaction> transactions,
    AppStrings strings,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final map = <DateTime, List<InventoryTransaction>>{};
    for (final tx in transactions) {
      final d = DateTime(
        tx.createdAt.year,
        tx.createdAt.month,
        tx.createdAt.day,
      );
      map.putIfAbsent(d, () => []).add(tx);
    }

    final sortedDates = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final d in sortedDates)
        _DateSection(
          label: d == today
              ? strings.todayLabel
              : (d == yesterday ? strings.yesterdayLabel : _formatDate(d)),
          items: map[d]!,
        ),
    ];
  }

  String _formatDate(DateTime d) {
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
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

class _DateSection {
  final String label;
  final List<InventoryTransaction> items;

  const _DateSection({required this.label, required this.items});
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppTheme.primary : AppTheme.surfaceMuted,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(
              color: isSelected ? AppTheme.primary : AppTheme.borderStrong,
              width: AppTheme.borderWidth,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppTheme.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final InventoryTransaction tx;

  const _TransactionCard({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isAddition = tx.delta >= 0;
    final deltaColor = isAddition ? AppTheme.success : AppTheme.primary;
    final isOrder = tx.type == InventoryTransactionType.orderDeduction;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: AppTheme.borderStrong,
          width: AppTheme.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  tx.itemName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Text(
                tx.formattedDelta,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: deltaColor,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isOrder
                      ? AppTheme.primaryLight
                      : AppTheme.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(
                    color: isOrder ? AppTheme.primary : AppTheme.borderStrong,
                  ),
                ),
                child: Text(
                  tx.type.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isOrder ? AppTheme.primary : AppTheme.ink,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Text(
                _formatTime(tx.createdAt),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.inkMuted,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${tx.formatQuantity(tx.previousQuantity)} → ${tx.formatQuantity(tx.newQuantity)}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: AppTheme.tabularFigures,
                ),
          ),
          if (tx.note != null && tx.note!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              isOrder ? 'Used in: ${tx.note}' : 'Note: ${tx.note}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.inkMuted,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}
