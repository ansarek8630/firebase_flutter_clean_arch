import 'package:flutter_test/flutter_test.dart';

import 'package:firebase_flutter_clean_arch/features/dashboard/domain/dashboard.dart';
import 'package:firebase_flutter_clean_arch/features/report/domain/usecases/generate_sales_report.dart';
import 'package:firebase_flutter_clean_arch/features/sales/domain/entities/sales_invoice.dart';

void main() {
  final sales = [
    SalesInvoice(
      date: DateTime(2026, 3, 2),
      customerCode: 'C1',
      customerName: 'Customer One',
      customerCategory: 'Wholesale',
      lines: const [
        SalesLine(
          itemCode: 'A',
          description: 'Item A',
          unit: 'PCS',
          brand: 'Brand A',
          photo: 'aXRlbS1waG90bw==',
          qty: 2,
          price: 10,
          cost: 6,
        ),
      ],
    ),
    SalesInvoice(
      date: DateTime(2026, 3, 3),
      customerCode: 'C2',
      customerName: 'Customer Two',
      customerCategory: 'Wholesale',
      lines: const [
        SalesLine(
          itemCode: 'A',
          description: 'Item A',
          unit: 'PCS',
          brand: 'Brand A',
          photo: 'aXRlbS1waG90bw==',
          qty: 1,
          price: 12,
          cost: 7,
        ),
      ],
    ),
    SalesInvoice(
      date: DateTime(2026, 4, 1),
      customerCode: 'C1',
      customerName: 'Customer One',
      customerCategory: 'Wholesale',
      lines: const [
        SalesLine(
          itemCode: 'A',
          description: 'Item A',
          unit: 'PCS',
          brand: 'Brand A',
          qty: 100,
          price: 10,
          cost: 6,
        ),
      ],
    ),
  ];

  test('report aggregates invoice rows and excludes outside the period', () {
    final report = const GenerateSalesReport()(
      sales,
      from: DateTime(2026, 3),
      until: DateTime(2026, 4),
      groupBy: 'Category',
    );

    expect(report.groups, hasLength(1));
    expect(report.groups.single.title, 'Wholesale');
    expect(report.groups.single.sales, 32);
    expect(report.groups.single.grossProfit, 13);
    expect(report.groups.single.items.single.quantity, 3);
    expect(report.groups.single.items.single.sales, 32);
    expect(report.groups.single.items.single.totalCost, 19);
    expect(report.groups.single.items.single.grossProfit, 13);
    expect(report.groups.single.items.single.photo, 'aXRlbS1waG90bw==');
  });

  test('dashboard summarizes month-to-date sales and historic cost', () {
    final summary = summarize(sales, DateTime(2026, 3, 3));

    expect(summary.sales, 32);
    expect(summary.profit, 13);
    expect(summary.topItem?.qty, 3);
  });
}
