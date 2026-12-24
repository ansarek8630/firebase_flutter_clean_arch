import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_flutter_clean_arch/features/invoice/data/models/invoice_model.dart';
import 'package:firebase_flutter_clean_arch/features/invoice/domain/entities/invoice.dart';

void main() {
  final invoice = Invoice(
    type: 'Tax Invoice',
    number: 'INV-2026-001',
    date: DateTime(2026, 12, 24),
    customerCode: 'C001',
    description: 'Office supplies',
    lines: const [
      InvoiceLine(id: '1', qty: 2, price: 10),
      InvoiceLine(id: '2', qty: 1, price: 5),
    ],
  );

  test('invoice total includes configurable VAT', () {
    expect(invoice.subtotal, 25);
    expect(invoice.taxAmount, 1.25);
    expect(invoice.total, 26.25);
    expect(invoice.copyWith(taxRate: 0).total, 25);
    expect(invoice.copyWith(paidAmount: 10).balanceDue, 16.25);
    expect(invoice.copyWith(paidAmount: 30).balanceDue, 0);
  });

  test('invoice cache mapping preserves invoice and line data', () {
    final restored = InvoiceModel.fromCache(
      InvoiceModel.fromInvoice(invoice).toCacheMap(),
    );

    expect(restored, InvoiceModel.fromInvoice(invoice));
    expect(restored.lines, invoice.lines);
    expect(restored.taxRate, 5);
    expect(restored.paidAmount, 0);
  });
}
