import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class WatchProducts {
   final ProductRepository repository;

   WatchProducts(this.repository);

   Stream<Either<Failure, List<ProductEntity>>> call(String uid) async * {
     yield* repository.watchProducts(uid);
   }
 }