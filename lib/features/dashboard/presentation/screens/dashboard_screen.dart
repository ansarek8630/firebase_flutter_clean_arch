import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/dashboard.dart';
import '../controllers/dashboard_providers.dart';
import '../../../sales/presentation/providers/sales_providers.dart';

const _palette = [
  AppColors.primary,
  AppColors.profit,
  Color(0xFF7D4E2D),
  AppColors.muted,
];
const _small = TextStyle(fontSize: 11, color: AppColors.muted);

String _money(double v) =>
    '${v < 0 ? '-' : ''}AED ${v.abs().round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ref
            .watch(dashboardProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(salesInvoicesProvider),
                  child: Text(
                    'Could not load the dashboard. Tap to retry.\n$e',
                  ),
                ),
              ),
              data: (s) => ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final salesCard = _kpi(
                        'Total sales',
                        _money(s.sales),
                        s.growth == null
                            ? 'Month to date'
                            : '${s.growth! >= 0 ? '+' : ''}${s.growth!.toStringAsFixed(1)}% MTD',
                      );
                      final profitCard = _kpi(
                        'Gross profit',
                        _money(s.profit),
                        '${s.margin.toStringAsFixed(1)}% margin',
                      );
                      if (constraints.maxWidth < 420) {
                        return Column(
                          children: [
                            salesCard,
                            const SizedBox(height: 12),
                            profitCard,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: salesCard),
                          const SizedBox(width: 12),
                          Expanded(child: profitCard),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _topItem(s.topItem),
                  const SizedBox(height: 16),
                  _trends(s.weeks),
                  const SizedBox(height: 16),
                  _categories(context, s.categories),
                ],
              ),
            ),
      ),
    );
  }

  Widget _title(String text) => Text(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );

  Widget _kpi(String title, String value, String note) => AppCard(
    padding: 14,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _small),
        const SizedBox(height: 8),
        FittedBox(
          child: Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          note,
          style: _small.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _topItem(TopItem? item) => AppCard(
    padding: 16,
    child: Row(
      children: [
        const Icon(
          Icons.build_circle_outlined,
          color: AppColors.primary,
          size: 36,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item == null
                    ? 'Top selling item'
                    : 'Top selling item, ${item.code}',
                style: _small,
              ),
              _title(item?.name ?? 'No sales this month'),
              if (item != null)
                Text(
                  '${item.qty.toStringAsFixed(item.qty % 1 == 0 ? 0 : 2)} sold, ${_money(item.revenue)} revenue',
                  style: _small,
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _trends(List<Week> weeks) {
    final max = weeks.fold(
      0.0,
      (m, w) => math.max(m, math.max(w.sales, w.profit)),
    );
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Sales trends'),
          const SizedBox(height: 8),
          Row(
            children: [
              _chartLegend(AppColors.primary, 'Sales'),
              const SizedBox(width: 16),
              _chartLegend(AppColors.profit, 'Profit'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: max > 0 ? max * 1.15 : 1,
                barGroups: [
                  for (var i = 0; i < weeks.length; i++)
                    BarChartGroupData(
                      x: i,
                      barsSpace: 4,
                      barRods: [
                        BarChartRodData(
                          toY: math.max(weeks[i].sales, 0),
                          color: AppColors.primary,
                          width: 12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        BarChartRodData(
                          toY: math.max(weeks[i].profit, 0),
                          color: AppColors.profit,
                          width: 12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                ],
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final week = value.toInt();
                        if (week < 0 || week >= weeks.length) {
                          return const SizedBox.shrink();
                        }
                        return Text('Wk ${week + 1}', style: _small);
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final label = rodIndex == 0 ? 'Sales' : 'Profit';
                      return BarTooltipItem(
                        '$label · Wk ${group.x + 1}: ${_money(rod.toY)}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartLegend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, size: 9, color: color),
      const SizedBox(width: 6),
      Text(label, style: _small),
    ],
  );

  Widget _categories(BuildContext context, Map<String, double> data) {
    final entries = data.entries.where((entry) => entry.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold(0.0, (sum, e) => sum + e.value);
    return AppCard(
      padding: 16,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _title('Sales by category'),
              TextButton(
                onPressed: () => context.push(AppRoutes.report),
                child: const Text('Full report'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (total == 0)
            const Text('No positive sales by category yet.', style: _small)
          else
            Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 24,
                      sections: [
                        for (var i = 0; i < entries.length; i++)
                          PieChartSectionData(
                            value: entries[i].value,
                            color: _palette[i % _palette.length],
                            radius: 44,
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < entries.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: _palette[i % _palette.length],
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(entries[i].key)),
                              Text(
                                '${(entries[i].value / total * 100).round()}%',
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
