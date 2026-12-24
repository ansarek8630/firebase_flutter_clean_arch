import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_async_view.dart';
import '../../../sales/presentation/providers/sales_providers.dart';
import '../../domain/entities/sales_report.dart';
import '../../domain/usecases/generate_sales_report.dart';

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key});

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final search = TextFormField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      hintText: 'Filter item or code...',
                      prefixIcon: Icon(Icons.search, size: 18),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  );
                  final period = DropdownButtonFormField<String>(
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
                  );
                  if (constraints.maxWidth < 420) {
                    return Column(
                      children: [
                        search,
                        const SizedBox(height: 8),
                        SizedBox(width: double.infinity, child: period),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(flex: 3, child: search),
                      const SizedBox(width: 10),
                      Expanded(flex: 2, child: period),
                    ],
                  );
                },
              ),
            ),

            Expanded(
              child: AppAsyncView(
                value: report,
                onRetry: () => ref.invalidate(salesInvoicesProvider),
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
                                          'AED ${totalSales.toStringAsFixed(2)} Sales',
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
                                        'AED ${totalProfit.toStringAsFixed(2)}',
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

class _GroupCard extends StatefulWidget {
  final SalesReportGroup group;

  const _GroupCard({required this.group});

  @override
  State<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<_GroupCard> {
  final _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    return Column(
      children: [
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
                '+AED ${group.grossProfit.toStringAsFixed(2)} GP',
                style: AppTheme.mono(
                  12,
                  FontWeight.w700,
                ).copyWith(color: AppColors.profit),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        AppCard(
          padding: 0,
          child: Scrollbar(
            controller: _horizontalController,
            thumbVisibility: true,
            notificationPredicate: (notification) =>
                notification.metrics.axis == Axis.horizontal,
            child: SingleChildScrollView(
              controller: _horizontalController,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 1100),
                child: DataTable(
                  headingRowColor: const WidgetStatePropertyAll(
                    Color(0xFFEFF4F2),
                  ),
                  columns: const [
                    DataColumn(label: Text('Item Code')),
                    DataColumn(label: Text('Description')),
                    DataColumn(label: Text('Photo (Thumbnail)')),
                    DataColumn(label: Text('Unit')),
                    DataColumn(label: Text('Qty'), numeric: true),
                    DataColumn(label: Text('Sale Amount'), numeric: true),
                    DataColumn(label: Text('Cost'), numeric: true),
                    DataColumn(
                      label: Text('Gross Profit\n(Sale Amount - Total Cost)'),
                      numeric: true,
                    ),
                  ],
                  rows: [
                    for (final item in group.items)
                      DataRow(
                        cells: [
                          DataCell(
                            Text(
                              item.code,
                              style: AppTheme.mono(11.5, FontWeight.w700),
                            ),
                          ),
                          DataCell(
                            SizedBox(
                              width: 160,
                              child: Text(
                                item.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataCell(_ReportThumbnail(photo: item.photo)),
                          DataCell(Text(item.unit)),
                          DataCell(Text(_quantity(item.quantity))),
                          DataCell(Text(_money(item.sales))),
                          DataCell(Text(_money(item.totalCost))),
                          DataCell(
                            Text(
                              _money(item.sales - item.totalCost),
                              style: const TextStyle(
                                color: AppColors.profit,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String _money(double value) => 'AED ${value.toStringAsFixed(2)}';

String _quantity(double value) => value.toStringAsFixed(value % 1 == 0 ? 0 : 2);

class _ReportThumbnail extends StatelessWidget {
  const _ReportThumbnail({required this.photo});

  final String? photo;

  @override
  Widget build(BuildContext context) {
    final encodedPhoto = photo;
    if (encodedPhoto == null || encodedPhoto.isEmpty) {
      return _placeholder();
    }

    try {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.memory(
          base64Decode(encodedPhoto),
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder(),
        ),
      );
    } on FormatException {
      return _placeholder();
    }
  }

  Widget _placeholder() => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: AppColors.bg,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AppColors.border),
    ),
    child: const Icon(
      Icons.inventory_2_outlined,
      size: 18,
      color: AppColors.primary,
    ),
  );
}

class _ReportPeriod {
  const _ReportPeriod(this.id, this.label, this.from, this.until);

  final String id;
  final String label;
  final DateTime from;
  final DateTime until;
}
