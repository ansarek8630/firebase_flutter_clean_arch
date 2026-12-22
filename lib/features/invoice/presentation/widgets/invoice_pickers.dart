import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';
import 'search_picker_sheet.dart';

Future<DateTime?> showInvoiceDatePicker(BuildContext context, DateTime initial) {
  return showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
}

Future<CustomerLookup?> showCustomerPicker(
  BuildContext context,
  List<CustomerLookup> customers,
) {
  return showSearchPicker<CustomerLookup>(
    context: context,
    title: 'Select customer',
    items: customers,
    primary: (c) => c.name,
    secondary: (c) => '${c.code} · ${c.category}',
  );
}

Future<ItemLookup?> showItemPicker(
  BuildContext context,
  List<ItemLookup> items,
) {
  return showSearchPicker<ItemLookup>(
    context: context,
    title: 'Select item',
    items: items,
    primary: (i) => i.code,
    secondary: (i) => '${i.description} · ${i.unit}',
    trailing: (i) => money(i.salesPrice),
  );
}

/// [autofocus] true = Search button, false = List button.
Future<InvoiceSummary?> showInvoicePicker(
  BuildContext context, {
  required List<InvoiceSummary> summaries,
  required Map<String, String> customerNames,
  required bool autofocus,
}) {
  return showSearchPicker<InvoiceSummary>(
    context: context,
    title: autofocus ? 'Search invoices' : 'All invoices',
    items: summaries.reversed.toList(),
    primary: (s) => s.number,
    secondary: (s) =>
        '${formatDate(s.date)} · ${customerNames[s.customerCode] ?? s.customerCode} · ${s.type}',
    trailing: (s) => money(s.total),
    autofocus: autofocus,
  );
}

Future<bool> confirmInvoiceDelete(BuildContext context, Invoice invoice) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete invoice?'),
      content: Text(
        '${invoice.number} and its ${invoice.lines.length} line(s) '
        'will be permanently removed.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed == true;
}