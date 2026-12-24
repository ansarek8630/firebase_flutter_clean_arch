import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/entities/invoice.dart';

class InvoicePdfService {
  Future<Uint8List> build(
    Invoice invoice, {
    required String customerName,
  }) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            'Stack Wave SMS',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text('${invoice.type}: ${invoice.number}'),
          pw.Text('Date: ${invoice.date.toIso8601String().substring(0, 10)}'),
          pw.Text('Customer: $customerName (${invoice.customerCode})'),
          pw.Text('Description: ${invoice.description}'),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400),
            columnWidths: const {
              0: pw.FlexColumnWidth(3),
              1: pw.FlexColumnWidth(1),
              2: pw.FlexColumnWidth(1.5),
              3: pw.FlexColumnWidth(1.5),
            },
            children: [
              _row(['Item', 'Qty', 'Price', 'Amount'], header: true),
              for (final line in invoice.lines)
                _row([
                  '${line.itemCode}  ${line.description}',
                  line.qty.toStringAsFixed(2),
                  line.price.toStringAsFixed(2),
                  line.amount.toStringAsFixed(2),
                ]),
            ],
          ),
          pw.SizedBox(height: 20),
          _amountRow('Subtotal', invoice.subtotal),
          _amountRow(
            'VAT (${invoice.taxRate.toStringAsFixed(2)}%)',
            invoice.taxAmount,
          ),
          pw.Divider(),
          _amountRow('Total AED', invoice.total, bold: true),
        ],
      ),
    );
    return document.save();
  }

  Future<void> share(Invoice invoice, {required String customerName}) async {
    await Printing.sharePdf(
      bytes: await build(invoice, customerName: customerName),
      filename: 'invoice-${_safeName(invoice.number)}.pdf',
    );
  }

  Future<void> print(Invoice invoice, {required String customerName}) async {
    final bytes = await build(invoice, customerName: customerName);
    await Printing.layoutPdf(
      name: 'invoice-${_safeName(invoice.number)}.pdf',
      onLayout: (_) async => bytes,
    );
  }

  String _safeName(String value) =>
      value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

  pw.TableRow _row(List<String> cells, {bool header = false}) => pw.TableRow(
    decoration: header
        ? const pw.BoxDecoration(color: PdfColors.grey200)
        : null,
    children: [
      for (final cell in cells)
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(
            cell,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ),
    ],
  );

  pw.Widget _amountRow(String label, double amount, {bool bold = false}) =>
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            'AED ${amount.toStringAsFixed(2)}',
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      );
}
