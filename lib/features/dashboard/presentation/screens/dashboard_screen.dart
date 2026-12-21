import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/app_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  // ---------------------------------------------------------------------------
  // Dummy Data
  // ---------------------------------------------------------------------------
  static const String _totalSales = '\$142,680';
  static const String _salesGrowth = '+11.4% MTD';
  static const String _grossProfit = '\$48,920';
  static const String _profitMargin = '34.3% Margin';

  static const String _topItemCode = 'ITM-1042';
  static const String _topItemName = 'Apex Industrial Drill';
  static const String _topItemSold = '184 PCS sold';
  static const String _topItemRevenue = '\$34,776 revenue';

  static const List<_WeeklyTrend> _weeklyTrends = [
    _WeeklyTrend(label: 'Wk 1', salesHeight: 78, profitHeight: 34),
    _WeeklyTrend(label: 'Wk 2', salesHeight: 85, profitHeight: 42),
    _WeeklyTrend(label: 'Wk 3', salesHeight: 76, profitHeight: 36),
    _WeeklyTrend(label: 'Wk 4', salesHeight: 95, profitHeight: 48),
  ];

  static const List<_CategoryShare> _categories = [
    _CategoryShare(name: 'Power Tools', percent: 48, color: AppColors.primary),
    _CategoryShare(
      name: 'Laser & Optics',
      percent: 30,
      color: AppColors.profit,
    ),
    _CategoryShare(name: 'Pneumatics', percent: 22, color: Color(0xFF7D4E2D)),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      title: 'Total Sales',
                      value: _totalSales,
                      badgeText: _salesGrowth,
                      badgeBg: AppColors.chip,
                      badgeTextColor: AppColors.primary,
                      trailingIcon: Icons.payments_outlined,
                      textTheme: t,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KpiCard(
                      title: 'Gross Profit',
                      value: _grossProfit,
                      badgeText: _profitMargin,
                      badgeBg: AppColors.profit.withOpacity(0.12),
                      badgeTextColor: AppColors.profit,
                      trailingIcon: Icons.trending_up_rounded,
                      textTheme: t,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Top Selling Item Card
              AppCard(
                padding: 16,
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.chip,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.build_circle_outlined,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Top Selling Item',
                                style: t.labelSmall?.copyWith(
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                _topItemCode,
                                style: AppTheme.mono(
                                  11,
                                  FontWeight.w700,
                                ).copyWith(color: AppColors.primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _topItemName,
                            style: t.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$_topItemSold · $_topItemRevenue',
                            style: t.bodySmall?.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              AppCard(
                padding: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sales Trends',
                              style: t.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Weekly revenue vs. gross profit',
                              style: t.bodySmall?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: const [
                            _LegendDot(
                              color: AppColors.primary,
                              label: 'Sales',
                            ),
                            SizedBox(width: 12),
                            _LegendDot(
                              color: AppColors.profit,
                              label: 'Profit',
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 160,
                      child: Row(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('45k', style: _axisStyle),
                              Text('30k', style: _axisStyle),
                              Text('15k', style: _axisStyle),
                              Text('0', style: _axisStyle),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: _weeklyTrends
                                  .map(
                                    (week) => _TrendBarPair(
                                      week: week,
                                      salesColor: AppColors.primary,
                                      profitColor: AppColors.profit,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              AppCard(
                padding: 16,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sales by Category',
                              style: t.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Share of invoiced revenue',
                              style: t.bodySmall?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () => context.push(AppRoutes.report),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: AppColors.primary,
                          ),
                          child: const Text('Full Report'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        SizedBox(
                          width: 108,
                          height: 108,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: 0.48,
                                strokeWidth: 16,
                                backgroundColor: const Color(0xFF3B7A57),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '100%',
                                    style: t.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '3 Groups',
                                    style: t.labelSmall?.copyWith(
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            children: _categories
                                .map((cat) => _CategoryRow(category: cat))
                                .toList(),
                          ),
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
    );
  }
}

// ============================================================================
// DUMMY DATA MODELS
// ============================================================================
class _WeeklyTrend {
  final String label;
  final double salesHeight;
  final double profitHeight;

  const _WeeklyTrend({
    required this.label,
    required this.salesHeight,
    required this.profitHeight,
  });
}

class _CategoryShare {
  final String name;
  final int percent;
  final Color color;

  const _CategoryShare({
    required this.name,
    required this.percent,
    required this.color,
  });
}

// ============================================================================
// UI HELPERS
// ============================================================================
const _axisStyle = TextStyle(fontSize: 10, color: AppColors.muted);

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String badgeText;
  final Color badgeBg;
  final Color badgeTextColor;
  final IconData trailingIcon;
  final TextTheme textTheme;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.trailingIcon,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(trailingIcon, size: 16, color: AppColors.muted),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badgeText,
              style: textTheme.labelSmall?.copyWith(
                color: badgeTextColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _TrendBarPair extends StatelessWidget {
  final _WeeklyTrend week;
  final Color salesColor;
  final Color profitColor;

  const _TrendBarPair({
    required this.week,
    required this.salesColor,
    required this.profitColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 12,
              height: week.salesHeight,
              decoration: BoxDecoration(
                color: salesColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 12,
              height: week.profitHeight,
              decoration: BoxDecoration(
                color: profitColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          week.label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final _CategoryShare category;

  const _CategoryRow({required this.category});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: category.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              category.name,
              style: const TextStyle(fontSize: 12.5, color: AppColors.text),
            ),
          ),
          Text(
            '${category.percent}%',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
