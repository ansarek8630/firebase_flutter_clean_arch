import 'package:equatable/equatable.dart';

class SalesReportLine extends Equatable {
  const SalesReportLine({
    required this.code,
    required this.description,
    required this.photo,
    required this.unit,
    required this.quantity,
    required this.sales,
    required this.totalCost,
    required this.grossProfit,
  });

  final String code;
  final String description;
  final String? photo;
  final String unit;
  final double quantity;
  final double sales;
  final double totalCost;
  final double grossProfit;

  @override
  List<Object?> get props => [
    code,
    description,
    photo,
    unit,
    quantity,
    sales,
    totalCost,
    grossProfit,
  ];
}

class SalesReportGroup extends Equatable {
  const SalesReportGroup({
    required this.title,
    required this.sales,
    required this.grossProfit,
    required this.items,
  });

  final String title;
  final double sales;
  final double grossProfit;
  final List<SalesReportLine> items;

  @override
  List<Object?> get props => [title, sales, grossProfit, items];
}

class SalesReport extends Equatable {
  const SalesReport(this.groups);

  final List<SalesReportGroup> groups;

  double get sales => groups.fold(0, (sum, group) => sum + group.sales);
  double get grossProfit =>
      groups.fold(0, (sum, group) => sum + group.grossProfit);
  double get quantity => groups.fold(
    0,
    (sum, group) =>
        sum + group.items.fold(0, (lineSum, item) => lineSum + item.quantity),
  );

  @override
  List<Object?> get props => [groups];
}
