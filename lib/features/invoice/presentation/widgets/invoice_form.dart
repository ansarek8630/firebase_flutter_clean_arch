import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/invoice.dart';
import '../controllers/invoice_editor_notifier.dart';
import 'invoice_header_card.dart';
import 'invoice_lines_section.dart';
import 'invoice_status_row.dart';
import 'invoice_total_card.dart';

class InvoiceForm extends ConsumerWidget {
  final Invoice invoice;
  final InvoiceMode mode;
  final int revision;
  final String? customerName;
  final String? position;
  final VoidCallback onPickDate;
  final VoidCallback onPickCustomer;
  final ValueChanged<String> onPickItem;

  const InvoiceForm({
    super.key,
    required this.invoice,
    required this.mode,
    required this.revision,
    required this.customerName,
    required this.position,
    required this.onPickDate,
    required this.onPickCustomer,
    required this.onPickItem,
  });

  bool get _editing => mode != InvoiceMode.view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(invoiceEditorProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InvoiceStatusRow(mode: mode, position: _editing ? null : position),
          const SizedBox(height: 12),
          InvoiceHeaderCard(
            invoice: invoice,
            editing: _editing,
            revision: revision,
            customerName: customerName,
            onTypeChanged: notifier.setType,
            onDateTap: onPickDate,
            onCustomerTap: onPickCustomer,
            onDescriptionChanged: notifier.setDescription,
            onTaxRateChanged: notifier.setTaxRate,
          ),
          const SizedBox(height: 16),
          InvoiceLinesSection(
            lines: invoice.lines,
            editing: _editing,
            revision: revision,
            onAddRow: notifier.addRow,
            onPickItem: onPickItem,
            onRemove: notifier.removeRow,
            onQtyChanged: notifier.setQty,
            onPriceChanged: notifier.setPrice,
          ),
          const SizedBox(height: 14),
          InvoiceTotalCard(invoice: invoice),
        ],
      ),
    );
  }
}
