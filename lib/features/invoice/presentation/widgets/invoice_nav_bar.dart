import 'package:flutter/material.dart';

class InvoiceNavBar extends StatelessWidget {
  final bool hasPrior;
  final bool hasNext;
  final bool canLookup;
  final VoidCallback onTop;
  final VoidCallback onPrior;
  final VoidCallback onNext;
  final VoidCallback onBottom;
  final VoidCallback onSearch;
  final VoidCallback onList;

  const InvoiceNavBar({
    super.key,
    required this.hasPrior,
    required this.hasNext,
    required this.canLookup,
    required this.onTop,
    required this.onPrior,
    required this.onNext,
    required this.onBottom,
    required this.onSearch,
    required this.onList,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavButton(Icons.first_page, 'Top', hasPrior, onTop),
          _NavButton(Icons.chevron_left, 'Prior', hasPrior, onPrior),
          _NavButton(Icons.chevron_right, 'Next', hasNext, onNext),
          _NavButton(Icons.last_page, 'Bottom', hasNext, onBottom),
          _NavButton(Icons.search, 'Search', canLookup, onSearch),
          _NavButton(Icons.list_alt, 'List', canLookup, onList),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  const _NavButton(this.icon, this.label, this.enabled, this.onTap);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = enabled
        ? scheme.primary
        : scheme.outline.withValues(alpha: 0.5);

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
