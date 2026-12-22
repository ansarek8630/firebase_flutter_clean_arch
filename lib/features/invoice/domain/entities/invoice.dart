import 'package:equatable/equatable.dart';

const invoiceTypes = ['Cash Sales', 'Credit Sales', 'Tax Invoice', 'Quotation'];

class InvoiceLine extends Equatable {
  final String id;
  final String itemCode;

  final String description;
  final String unit;
  final double qty;
  final double price;
  final double cost;

  const InvoiceLine({
    required this.id,
    this.itemCode = '',
    this.description = '',
    this.unit = '',
    this.qty = 1,
    this.price = 0,
    this.cost = 0,
  });

  double get amount => qty * price;

  InvoiceLine copyWith({
    String? itemCode,
    String? description,
    String? unit,
    double? qty,
    double? price,
    double? cost,
  }) {
    return InvoiceLine(
      id: id,
      itemCode: itemCode ?? this.itemCode,
      description: description ?? this.description,
      unit: unit ?? this.unit,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      cost: cost ?? this.cost,
    );
  }

  @override
  List<Object?> get props => [
    id,
    itemCode,
    description,
    unit,
    qty,
    price,
    cost,
  ];
}

class Invoice extends Equatable {
  final String type;
  final String number;
  final DateTime date;
  final String customerCode;
  final String description;
  final List<InvoiceLine> lines;

  const Invoice({
    required this.type,
    required this.number,
    required this.date,
    required this.customerCode,
    required this.description,
    required this.lines,
  });

  String get key => '$type-$number';

  double get total => lines.fold<double>(0, (sum, l) => sum + l.amount);

  Invoice copyWith({
    String? type,
    String? number,
    DateTime? date,
    String? customerCode,
    String? description,
    List<InvoiceLine>? lines,
  }) {
    return Invoice(
      type: type ?? this.type,
      number: number ?? this.number,
      date: date ?? this.date,
      customerCode: customerCode ?? this.customerCode,
      description: description ?? this.description,
      lines: lines ?? this.lines,
    );
  }

  @override
  List<Object?> get props => [
    type,
    number,
    date,
    customerCode,
    description,
    lines,
  ];
}

/// Header-only view used for navigation and the lookup list.
class InvoiceSummary extends Equatable {
  final String type;
  final String number;
  final DateTime date;
  final String customerCode;
  final String description;
  final double total;

  const InvoiceSummary({
    required this.type,
    required this.number,
    required this.date,
    required this.customerCode,
    required this.description,
    required this.total,
  });

  String get key => '$type-$number';

  @override
  List<Object?> get props => [
    type,
    number,
    date,
    customerCode,
    description,
    total,
  ];
}
