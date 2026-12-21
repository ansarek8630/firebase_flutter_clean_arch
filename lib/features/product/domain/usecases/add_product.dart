import 'package:fpdart/fpdart.dart';

import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class AddProduct {
  final ProductRepository repository;
  AddProduct(this.repository);

  Future<Either<Failure, Unit>> call(String uid, ProductEntity product) =>
      repository.addProduct(uid, product);
}