import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../sales/presentation/providers/sales_providers.dart';
import '../../domain/entities/sales_report.dart';
import '../../domain/usecases/generate_sales_report.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportScreen> {
  String _groupBy = 'Customer';
  String _period = 'mtd';
  String _searchQuery = '';

  static const List<String> _groupOptions = ['Customer', 'Category', 'Brand'];

  List<_ReportPeriod> _periods(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final currentMonth = DateTime(now.year, now.month);
    final quarterMonth = ((now.month - 1) ~/ 3) * 3 + 1;
    final quarterStart = DateTime(now.year, quarterMonth);
    return [
      _ReportPeriod(
        'mtd',
        '${_monthLabel(now)} (MTD)',
        currentMonth,
        today.add(const Duration(days: 1)),
      ),
      _ReportPeriod(
        'previous',
        _monthLabel(DateTime(now.year, now.month - 1)),
        DateTime(now.year, now.month - 1),
        currentMonth,
      ),
      _ReportPeriod(
        'quarter',
        'Q${((now.month - 1) ~/ 3) + 1} ${now.year}',
        quarterStart,
        today.add(const Duration(days: 1)),
      ),
      _ReportPeriod(
        'ytd',
        'YTD ${now.year}',
        DateTime(now.year),
        today.add(const Duration(days: 1)),
      ),
    ];
  }

  String _monthLabel(DateTime date) =>
      '${_monthNames[date.month - 1]} ${date.year}';

  static const _monthNames = [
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

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final periods = _periods(now);
    final selectedPeriod = periods.firstWhere(
      (period) => period.id == _period,
      orElse: () => periods.first,
    );
    final salesAsync = ref.watch(salesInvoicesProvider);
    final report = salesAsync.whenData(
      (sales) => const GenerateSalesReport()(
        sales,
        from: selectedPeriod.from,
        until: selectedPeriod.until,
        groupBy: _groupBy,
      ),
    );
    final groups = report.value?.groups ?? const <SalesReportGroup>[];

    final filteredGroups = groups.where((group) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return group.title.toLowerCase().contains(q) ||
          group.items.any(
            (item) =>
                item.code.toLowerCase().contains(q) ||
                item.description.toLowerCase().contains(q),
          );
    }).toList();

    final totalSales = filteredGroups.fold<double>(
      0,
      (sum, group) => sum + group.sales,
    );
    final totalProfit = filteredGroups.fold<double>(
      0,
      (sum, group) => sum + group.grossProfit,
    );
    final totalQuantity = filteredGroups.fold<double>(
      0,
      (sum, group) =>
          sum + group.items.fold(0, (lineSum, item) => lineSum + item.quantity),
    );

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // -----------------------------------------------------------------
            // Group By Switcher
            // -----------------------------------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Row(
                children: [
                  Text(
                    'Group By:',
                    style: t.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _groupOptions.map((option) {
                          final selected = _groupBy == option;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(option),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _groupBy = option),
                              selectedColor: AppColors.primary,
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.muted,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              showCheckmark: false,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // -----------------------------------------------------------------
            // Search + Period Filters
            // -----------------------------------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: const InputDecoration(
                        hintText: 'Filter item or code...',
                        prefixIcon: Icon(Icons.search, size: 18),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedPeriod.id,
                      isExpanded: true,
                      items: periods
                          .map(
                            (period) => DropdownMenuItem(
                              value: period.id,
                              child: Text(
                                period.label,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _period = v);
                      },
                    ),
                  ),
                ],
              ),
            ),

            // -----------------------------------------------------------------
            // Scrollable Report Body
            // -----------------------------------------------------------------
            Expanded(
              child: report.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(salesInvoicesProvider),
                    child: Text('Could not load report. Tap to retry.\n$error'),
                  ),
                ),
                data: (_) => filteredGroups.isEmpty
                    ? const Center(
                        child: Text(
                          'No matching report rows found.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        child: Column(
                          children: [
                            ...filteredGroups.map(
                              (group) => Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _GroupCard(group: group),
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Grand Total Summary Card
                            AppCard(
                              padding: 16,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Grand Total (${totalQuantity.toStringAsFixed(totalQuantity % 1 == 0 ? 0 : 2)} Units)',
                                          style: t.labelSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '\$${totalSales.toStringAsFixed(2)} Sales',
                                          style: AppTheme.mono(
                                            13.5,
                                            FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Total Gross Profit',
                                        style: t.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${totalProfit.toStringAsFixed(2)}',
                                        style: AppTheme.mono(
                                          17,
                                          FontWeight.w800,
                                        ).copyWith(color: AppColors.profit),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// GROUP CARD
// ============================================================================
class _GroupCard extends StatelessWidget {
  final SalesReportGroup group;

  const _GroupCard({required this.group});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Group Header Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.chip,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.folder_open_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  group.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Text(
                '+\$${group.grossProfit.toStringAsFixed(2)} GP',
                style: AppTheme.mono(
                  12,
                  FontWeight.w700,
                ).copyWith(color: AppColors.profit),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Items Table Card
        AppCard(
          padding: 0,
          child: Column(
            children: [
              // Table Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF4F2),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  children: const [
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Photo',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Item Code',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Unit',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Table Rows
              ...List.generate(group.items.length, (index) {
                final item = group.items[index];
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: index == 0
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: AppColors.bg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Icon(
                              Icons.inventory_2_outlined,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          item.code,
                          style: AppTheme.mono(11.5, FontWeight.w700),
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: Text(
                          item.description,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          item.unit,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReportPeriod {
  const _ReportPeriod(this.id, this.label, this.from, this.until);

  final String id;
  final String label;
  final DateTime from;
  final DateTime until;
}
