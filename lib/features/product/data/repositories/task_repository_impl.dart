import 'package:fpdart/fpdart.dart';

import 'package:firebase_flutter_clean_arch/core/error/exceptions.dart';
import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remote;
  ProductRepositoryImpl(this.remote);

  @override
  Stream<Either<Failure, List<ProductEntity>>> watchProducts(
    String uid,
  ) async* {
    try {
      await for (final products in remote.watchProducts(uid)) {
        yield Right(products);
      }
    } on ServerException catch (e) {
      yield Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> addProduct(
    String uid,
    ProductEntity product,
  ) =>
      _guard(() => remote.addProduct(uid, ProductModel.fromEntity(product)));

  @override
  Future<Either<Failure, Unit>> updateProduct(
    String uid,
    ProductEntity product,
  ) =>
      _guard(() => remote.updateProduct(uid, ProductModel.fromEntity(product)));

  @override
  Future<Either<Failure, Unit>> deleteProduct(String uid, String productId) =>
      _guard(() => remote.deleteProduct(uid, productId));

  Future<Either<Failure, Unit>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}