import 'package:fpdart/fpdart.dart';

import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import '../repositories/product_repository.dart';

class DeleteProduct {
  final ProductRepository repository;
  DeleteProduct(this.repository);

  Future<Either<Failure, Unit>> call(String uid, String productId) =>
      repository.deleteProduct(uid, productId);
}