abstract class Master {
  String get code;
}

class Item implements Master {
  const Item({
    required this.code,
    required this.description,
    required this.unit,
    required this.cost,
    required this.price,
    this.brand = '',
    this.supplier = '',
    this.photo,
  });

  @override
  final String code;
  final String description, unit, brand, supplier;
  final double cost, price;
  final String? photo;
}

class Customer implements Master {
  const Customer({
    required this.code,
    required this.name,
    required this.category,
    this.address = '',
    this.mobile = '',
    this.email = '',
  });

  @override
  final String code;
  final String name, category, address, mobile, email;
}
