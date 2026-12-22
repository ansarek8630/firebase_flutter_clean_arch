class InvoiceLine {
  const InvoiceLine({required this.itemCode, required this.description,
      required this.qty, required this.price, required this.cost});
  final String itemCode, description;
  final double qty, price, cost;
  double get revenue => qty * price;
  double get profit => qty * (price - cost);
}

class Invoice {
  const Invoice({required this.date, required this.customerCategory, required this.lines});
  final DateTime date;
  final String customerCategory;
  final List<InvoiceLine> lines;
}

abstract class InvoiceRepository {
  Stream<List<Invoice>> watchSince(DateTime from);
}

class TopItem {
  TopItem(this.code, this.name);
  final String code, name;
  double qty = 0, revenue = 0;
}

class Week {
  double sales = 0, profit = 0;
}

class DashboardSummary {
  double sales = 0, profit = 0;
  double? growth; // % against the same days of last month
  TopItem? topItem;
  final weeks = List.generate(4, (_) => Week()); // days 1-7, 8-14, 15-21, 22+
  final categories = <String, double>{};
  double get margin => sales == 0 ? 0 : profit / sales * 100;
}

/// Month-to-date figures. Pure Dart, so it can be unit tested.
DashboardSummary summarize(List<Invoice> invoices, DateTime now) {
  final s = DashboardSummary();
  final items = <String, TopItem>{};
  var previous = 0.0;
  final lastMonth = DateTime(now.year, now.month - 1);

  for (final invoice in invoices) {
    final d = invoice.date;
    final total = invoice.lines.fold(0.0, (sum, l) => sum + l.revenue);
    if (d.year == lastMonth.year && d.month == lastMonth.month && d.day <= now.day) {
      previous += total;
    }
    if (d.year != now.year || d.month != now.month || d.day > now.day) continue;

    final week = s.weeks[((d.day - 1) ~/ 7).clamp(0, 3)];
    s.categories.update(invoice.customerCategory, (v) => v + total, ifAbsent: () => total);
    for (final l in invoice.lines) {
      s.sales += l.revenue;
      s.profit += l.profit;
      week.sales += l.revenue;
      week.profit += l.profit;
      items.putIfAbsent(l.itemCode, () => TopItem(l.itemCode, l.description))
        ..qty += l.qty
        ..revenue += l.revenue;
    }
  }
  if (previous > 0) s.growth = (s.sales - previous) / previous * 100;
  for (final item in items.values) {
    if (s.topItem == null || item.qty > s.topItem!.qty) s.topItem = item;
  }
  return s;
}
