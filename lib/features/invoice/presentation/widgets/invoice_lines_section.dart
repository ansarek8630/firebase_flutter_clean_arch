import 'package:flutter/material.dart';

import '../../domain/entities/invoice.dart';
import 'line_item_row.dart';

class InvoiceLinesSection extends StatelessWidget {
  final List<InvoiceLine> lines;
  final bool editing;
  final int revision;
  final VoidCallback onAddRow;
  final ValueChanged<String> onPickItem;
  final ValueChanged<String> onRemove;
  final void Function(String lineId, String value) onQtyChanged;
  final void Function(String lineId, String value) onPriceChanged;

  const InvoiceLinesSection({
    super.key,
    required this.lines,
    required this.editing,
    required this.revision,
    required this.onAddRow,
    required this.onPickItem,
    required this.onRemove,
    required this.onQtyChanged,
    required this.onPriceChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LinesHeader(editing: editing, onAddRow: onAddRow),
        const SizedBox(height: 10),
        Card(
          child: lines.isEmpty
              ? const _EmptyRows()
              : Column(
                  children: [
                    for (final (index, line) in lines.indexed) ...[
                      if (index > 0) const Divider(height: 1),
                      LineItemRow(
                        key: ValueKey('$revision-${line.id}'),
                        line: line,
                        revision: revision,
                        editing: editing,
                        onPickItem: () => onPickItem(line.id),
                        onRemove: () => onRemove(line.id),
                        onQtyChanged: (value) => onQtyChanged(line.id, value),
                        onPriceChanged: (value) =>
                            onPriceChanged(line.id, value),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _LinesHeader extends StatelessWidget {
  final bool editing;
  final VoidCallback onAddRow;
  const _LinesHeader({required this.editing, required this.onAddRow});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Line Items',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        FilledButton.icon(
          onPressed: editing ? onAddRow : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Add Row'),
        ),
      ],
    );
  }
}

class _EmptyRows extends StatelessWidget {
  const _EmptyRows();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: Text('No rows. Tap Add Row.')),
    );
  }
}