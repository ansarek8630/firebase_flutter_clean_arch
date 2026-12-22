import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String description;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.description,
  });

  ProductEntity copyWith({String? id, String? name, String? description}) {
    return ProductEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => [id, name, description];
}
