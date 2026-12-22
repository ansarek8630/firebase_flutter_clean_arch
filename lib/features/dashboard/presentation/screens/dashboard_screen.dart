import 'dart:math' as math;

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
    '${v < 0 ? '-' : ''}\$${v.abs().round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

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
                  Row(
                    children: [
                      Expanded(
                        child: _kpi(
                          'Total sales',
                          _money(s.sales),
                          s.growth == null
                              ? 'Month to date'
                              : '${s.growth! >= 0 ? '+' : ''}${s.growth!.toStringAsFixed(1)}% MTD',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _kpi(
                          'Gross profit',
                          _money(s.profit),
                          '${s.margin.toStringAsFixed(1)}% margin',
                        ),
                      ),
                    ],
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
    Widget bar(double v, Color color) => Container(
      width: 12,
      height: max == 0 ? 0 : 120 * math.max(v, 0) / max,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Sales trends'),
          Text(
            'Blue: sales, green: profit. Tallest bar: ${_money(max)}',
            style: _small,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 145,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < weeks.length; i++)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          bar(weeks[i].sales, AppColors.primary),
                          bar(weeks[i].profit, AppColors.profit),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Wk ${i + 1}', style: _small),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categories(BuildContext context, Map<String, double> data) {
    final entries = data.entries.toList()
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
            const Text('No invoices this month yet.', style: _small)
          else
            Row(
              children: [
                CustomPaint(
                  size: const Size.square(100),
                  painter: _Donut([for (final e in entries) e.value / total]),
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

class _Donut extends CustomPainter {
  _Donut(this.shares);
  final List<double> shares;

  @override
  void paint(Canvas canvas, Size size) {
    var start = -math.pi / 2;
    for (var i = 0; i < shares.length; i++) {
      final sweep = shares[i] * 2 * math.pi;
      canvas.drawArc(
        (Offset.zero & size).deflate(8),
        start,
        sweep,
        false,
        Paint()
          ..color = _palette[i % _palette.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_Donut old) => true;
}
