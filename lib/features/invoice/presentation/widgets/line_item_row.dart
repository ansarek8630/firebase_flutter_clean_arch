import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/invoice.dart';

TextStyle monoStyle({double size = 12, FontWeight weight = FontWeight.w600}) {
  return TextStyle(
    fontFamily: 'monospace',
    fontSize: size,
    fontWeight: weight,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

class LineItemRow extends StatelessWidget {
  final InvoiceLine line;
  final int revision;
  final bool editing;
  final VoidCallback onPickItem;
  final VoidCallback onRemove;
  final ValueChanged<String> onQtyChanged;
  final ValueChanged<String> onPriceChanged;

  const LineItemRow({
    super.key,
    required this.line,
    required this.revision,
    required this.editing,
    required this.onPickItem,
    required this.onRemove,
    required this.onQtyChanged,
    required this.onPriceChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasItem = line.itemCode.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: editing ? onPickItem : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: hasItem
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(line.itemCode, style: monoStyle()),
                              Text(
                                line.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Icon(Icons.search, size: 18, color: scheme.primary),
                              const SizedBox(width: 6),
                              Text(
                                'Select item',
                                style: TextStyle(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              if (editing)
                IconButton(
                  tooltip: 'Remove row',
                  color: scheme.error,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onRemove,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 104,
                child: _NumberField(
                  fieldKey: ValueKey('qty-$revision-${line.id}'),
                  label: 'Qty',
                  suffix: line.unit,
                  initial: qtyText(line.qty),
                  editing: editing,
                  onChanged: onQtyChanged,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 104,
                child: _NumberField(
                  fieldKey: ValueKey('price-$revision-${line.id}-${line.itemCode}'),
                  label: 'Price',
                  initial: line.price.toStringAsFixed(2),
                  editing: editing,
                  onChanged: onPriceChanged,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Amount',
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          money(line.amount),
                          style: monoStyle(size: 14, weight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  final Key fieldKey;
  final String label;
  final String? suffix;
  final String initial;
  final bool editing;
  final ValueChanged<String> onChanged;

  const _NumberField({
    required this.fieldKey,
    required this.label,
    required this.initial,
    required this.editing,
    required this.onChanged,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      initialValue: initial,
      readOnly: !editing,
      textAlign: TextAlign.right,
      style: monoStyle(size: 13, weight: FontWeight.w700),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        suffixText: (suffix == null || suffix!.isEmpty) ? null : suffix,
      ),
      onChanged: onChanged,
    );
  }
}