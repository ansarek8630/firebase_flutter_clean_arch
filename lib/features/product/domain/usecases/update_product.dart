import 'package:fpdart/fpdart.dart';

import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class UpdateProduct {
  final ProductRepository repository;
  UpdateProduct(this.repository);

  Future<Either<Failure, Unit>> call(String productId, ProductEntity product) =>
      repository.updateProduct(productId, product);
}