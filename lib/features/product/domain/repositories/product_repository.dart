import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';

abstract class ProductRepository {
  Stream<Either<Failure, List<ProductEntity>>> watchProducts(String uid);

  Future<Either<Failure, Unit>> addProduct(String uid,ProductEntity product);

  Future<Either<Failure, Unit>> updateProduct(String productId, ProductEntity product);

  Future<Either<Failure, Unit>> deleteProduct(String uid, String productId);
}