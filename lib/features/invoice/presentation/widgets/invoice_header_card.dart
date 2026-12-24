import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/invoice.dart';

class InvoiceHeaderCard extends StatelessWidget {
  final Invoice invoice;
  final bool editing;
  final int revision;
  final String? customerName;
  final ValueChanged<String> onTypeChanged;
  final VoidCallback onDateTap;
  final VoidCallback onCustomerTap;
  final ValueChanged<String> onDescriptionChanged;
  final ValueChanged<String> onTaxRateChanged;

  const InvoiceHeaderCard({
    super.key,
    required this.invoice,
    required this.editing,
    required this.revision,
    required this.customerName,
    required this.onTypeChanged,
    required this.onDateTap,
    required this.onCustomerTap,
    required this.onDescriptionChanged,
    required this.onTaxRateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _TypeField(
                    type: invoice.type,
                    revision: revision,
                    editing: editing,
                    onChanged: onTypeChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _NumberField(number: invoice.number)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _DateField(
                    date: invoice.date,
                    onTap: editing ? onDateTap : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CustomerField(
                    code: invoice.customerCode,
                    name: customerName,
                    onTap: editing ? onCustomerTap : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _DescriptionField(
              description: invoice.description,
              revision: revision,
              editing: editing,
              onChanged: onDescriptionChanged,
            ),
            const SizedBox(height: 12),
            _TaxRateField(
              rate: invoice.taxRate,
              revision: revision,
              editing: editing,
              onChanged: onTaxRateChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeField extends StatelessWidget {
  final String type;
  final int revision;
  final bool editing;
  final ValueChanged<String> onChanged;

  const _TypeField({
    required this.type,
    required this.revision,
    required this.editing,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final types = <String>{...invoiceTypes, type}.toList();

    return LabeledField(
      label: 'Invoice Type',
      child: DropdownButtonFormField<String>(
        key: ValueKey('type-$revision-$type'),
        initialValue: type,
        isExpanded: true,
        items: [
          for (final t in types) DropdownMenuItem(value: t, child: Text(t)),
        ],
        onChanged: editing
            ? (value) {
                if (value != null) onChanged(value);
              }
            : null,
      ),
    );
  }
}

class _TaxRateField extends StatelessWidget {
  final double rate;
  final int revision;
  final bool editing;
  final ValueChanged<String> onChanged;

  const _TaxRateField({
    required this.rate,
    required this.revision,
    required this.editing,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => LabeledField(
    label: 'VAT Rate (%)',
    child: TextFormField(
      key: ValueKey('tax-$revision'),
      initialValue: rate.toStringAsFixed(2),
      readOnly: !editing,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      onChanged: onChanged,
      decoration: const InputDecoration(hintText: '5.00'),
    ),
  );
}

class _NumberField extends StatelessWidget {
  final String number;
  const _NumberField({required this.number});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LabeledField(
      label: 'Invoice Number',
      child: TextFormField(
        key: ValueKey('number-$number'),
        initialValue: number,
        readOnly: true,
        style: AppTheme.mono(),
        decoration: InputDecoration(
          filled: true,
          fillColor: scheme.surfaceContainerHigh,
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback? onTap;
  const _DateField({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: 'Invoice Date',
      child: TextFormField(
        key: ValueKey('date-${formatDate(date)}'),
        initialValue: formatDate(date),
        readOnly: true,
        style: AppTheme.mono(),
        onTap: onTap,
        decoration: const InputDecoration(
          suffixIcon: Icon(Icons.calendar_today_outlined, size: 16),
        ),
      ),
    );
  }
}

class _CustomerField extends StatelessWidget {
  final String code;
  final String? name;
  final VoidCallback? onTap;
  const _CustomerField({
    required this.code,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: 'Customer',
      child: TextFormField(
        key: ValueKey('customer-$code-${name ?? ''}'),
        initialValue: name ?? code,
        readOnly: true,
        onTap: onTap,
        decoration: const InputDecoration(
          hintText: 'Select customer',
          suffixIcon: Icon(Icons.arrow_drop_down),
        ),
      ),
    );
  }
}

class _DescriptionField extends StatelessWidget {
  final String description;
  final int revision;
  final bool editing;
  final ValueChanged<String> onChanged;

  const _DescriptionField({
    required this.description,
    required this.revision,
    required this.editing,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: 'Invoice Description',
      child: TextFormField(
        key: ValueKey('desc-$revision'),
        initialValue: description,
        readOnly: !editing,
        onChanged: onChanged,
      ),
    );
  }
}
