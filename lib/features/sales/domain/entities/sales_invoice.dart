import 'package:equatable/equatable.dart';

class SalesLine extends Equatable {
  const SalesLine({
    required this.itemCode,
    required this.description,
    required this.unit,
    required this.brand,
    this.photo,
    required this.qty,
    required this.price,
    required this.cost,
  });

  final String itemCode;
  final String description;
  final String unit;
  final String brand;
  final String? photo;
  final double qty;
  final double price;
  final double cost;

  double get revenue => qty * price;
  double get profit => qty * (price - cost);

  @override
  List<Object?> get props => [
    itemCode,
    description,
    unit,
    brand,
    photo,
    qty,
    price,
    cost,
  ];
}

class SalesInvoice extends Equatable {
  const SalesInvoice({
    required this.date,
    required this.customerCode,
    required this.customerName,
    required this.customerCategory,
    required this.lines,
  });

  final DateTime date;
  final String customerCode;
  final String customerName;
  final String customerCategory;
  final List<SalesLine> lines;

  @override
  List<Object?> get props => [
    date,
    customerCode,
    customerName,
    customerCategory,
    lines,
  ];
}
