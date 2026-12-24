import 'package:equatable/equatable.dart';

class CustomerLookup extends Equatable {
  final String code;
  final String name;
  final String category;

  const CustomerLookup({
    required this.code,
    required this.name,
    required this.category,
  });

  @override
  List<Object?> get props => [code, name, category];
}

class ItemLookup extends Equatable {
  final String code;
  final String description;
  final String unit;
  final double salesPrice;
  final double cost;
  final bool stockTracked;
  final double stockOnHand;

  const ItemLookup({
    required this.code,
    required this.description,
    required this.unit,
    required this.salesPrice,
    this.cost = 0,
    this.stockTracked = false,
    this.stockOnHand = 0,
  });

  @override
  List<Object?> get props => [
    code,
    description,
    unit,
    salesPrice,
    cost,
    stockTracked,
    stockOnHand,
  ];
}
