import '../../../sales/domain/entities/sales_invoice.dart';
import '../entities/sales_report.dart';

class GenerateSalesReport {
  const GenerateSalesReport();

  SalesReport call(
    List<SalesInvoice> invoices, {
    required DateTime from,
    required DateTime until,
    required String groupBy,
  }) {
    final grouped = <String, _GroupBuilder>{};
    for (final invoice in invoices) {
      if (invoice.date.isBefore(from) || !invoice.date.isBefore(until)) {
        continue;
      }

      for (final line in invoice.lines) {
        final title = switch (groupBy) {
          'Category' => invoice.customerCategory,
          'Brand' => line.brand,
          _ => invoice.customerName,
        };
        final group = grouped.putIfAbsent(title, () => _GroupBuilder(title));
        group.sales += line.revenue;
        group.grossProfit += line.profit;
        group.addLine(line);
      }
    }

    final groups = grouped.values.map((group) => group.build()).toList()
      ..sort((a, b) => b.grossProfit.compareTo(a.grossProfit));
    return SalesReport(groups);
  }
}

class _GroupBuilder {
  _GroupBuilder(this.title);

  final String title;
  double sales = 0;
  double grossProfit = 0;
  final Map<String, _LineBuilder> _lines = {};

  void addLine(SalesLine line) {
    _lines.putIfAbsent(line.itemCode, () => _LineBuilder(line))
      ..quantity += line.qty
      ..sales += line.revenue
      ..totalCost += line.qty * line.cost
      ..grossProfit += line.profit;
  }

  SalesReportGroup build() {
    final items = _lines.values.map((line) => line.build()).toList()
      ..sort((a, b) => b.grossProfit.compareTo(a.grossProfit));
    return SalesReportGroup(
      title: title,
      sales: sales,
      grossProfit: grossProfit,
      items: items,
    );
  }
}

class _LineBuilder {
  _LineBuilder(SalesLine line)
    : code = line.itemCode,
      description = line.description,
      photo = line.photo,
      unit = line.unit;

  final String code;
  final String description;
  final String? photo;
  final String unit;
  double quantity = 0;
  double sales = 0;
  double totalCost = 0;
  double grossProfit = 0;

  SalesReportLine build() => SalesReportLine(
    code: code,
    description: description,
    photo: photo,
    unit: unit,
    quantity: quantity,
    sales: sales,
    totalCost: totalCost,
    grossProfit: grossProfit,
  );
}
