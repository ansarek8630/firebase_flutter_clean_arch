import 'package:flutter/material.dart';

import '../controllers/invoice_editor_notifier.dart';

class InvoiceStatusRow extends StatelessWidget {
  final InvoiceMode mode;

  /// For example "3 of 12". Pass null to hide it.
  final String? position;

  const InvoiceStatusRow({super.key, required this.mode, this.position});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final (label, color) = switch (mode) {
      InvoiceMode.view => ('VIEW', scheme.surfaceContainerHigh),
      InvoiceMode.add => ('NEW INVOICE', scheme.primaryContainer),
      InvoiceMode.edit => ('EDITING', scheme.tertiaryContainer),
    };

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(label, style: theme.textTheme.labelSmall),
        ),
        const Spacer(),
        if (position != null)
          Text(
            'Invoice $position',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }
}