import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportScreen> {
  String _groupBy = 'Customer'; // Customer | Category | Brand
  String _period = 'Dec 2026 (MTD)';
  String _searchQuery = '';

  static const List<String> _groupOptions = ['Customer', 'Category', 'Brand'];

  static const List<String> _periods = [
    'Dec 2026 (MTD)',
    'Nov 2026',
    'Q4 2026',
    'YTD 2026',
  ];

  // Dummy grouped report data
  static const List<_ReportGroup> _groups = [
    _ReportGroup(
      title: 'Horizon Retail LLC',
      grossProfit: 578.00,
      items: [
        _ReportLineItem(
          code: 'ITM-1042',
          description: 'Apex Industrial Drill',
          unit: 'PCS',
          icon: Icons.build_circle_outlined,
        ),
        _ReportLineItem(
          code: 'ITM-2088',
          description: 'Laser Distance Meter',
          unit: 'UNIT',
          icon: Icons.straighten_rounded,
        ),
      ],
    ),
    _ReportGroup(
      title: 'Al-Futtaim Trading Co.',
      grossProfit: 315.00,
      items: [
        _ReportLineItem(
          code: 'ITM-3015',
          description: 'Air Compressor 24L',
          unit: 'BOX',
          icon: Icons.compress_rounded,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    final filteredGroups = _groups.where((group) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return group.title.toLowerCase().contains(q) ||
          group.items.any(
            (item) =>
                item.code.toLowerCase().contains(q) ||
                item.description.toLowerCase().contains(q),
          );
    }).toList();

    final totalItems = filteredGroups.fold<int>(
      0,
      (sum, g) => sum + g.items.length,
    );
    final totalSales = filteredGroups.fold<double>(
      0,
      (sum, g) => sum + (g.grossProfit * 2.9), // dummy sales figure
    );
    final totalProfit = filteredGroups.fold<double>(
      0,
      (sum, g) => sum + g.grossProfit,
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
                      value: _period,
                      isExpanded: true,
                      items: _periods
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(
                                p,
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
              child: filteredGroups.isEmpty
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
                                        'Grand Total ($totalItems Units)',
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
          ],
        ),
      ),
    );
  }

  Widget _headerBtn(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, size: 18, color: AppColors.primary),
    );
  }
}

// ============================================================================
// GROUP CARD
// ============================================================================
class _GroupCard extends StatelessWidget {
  final _ReportGroup group;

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
            border: Border.all(color: AppColors.primary.withOpacity(0.15)),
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
                              item.icon,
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

// ============================================================================
// DUMMY MODELS
// ============================================================================
class _ReportGroup {
  final String title;
  final double grossProfit;
  final List<_ReportLineItem> items;

  const _ReportGroup({
    required this.title,
    required this.grossProfit,
    required this.items,
  });
}

class _ReportLineItem {
  final String code;
  final String description;
  final String unit;
  final IconData icon;

  const _ReportLineItem({
    required this.code,
    required this.description,
    required this.unit,
    required this.icon,
  });
}
