import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:firebase_flutter_clean_arch/core/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/add_product.dart';
import '../../domain/usecases/delete_product.dart';
import '../../domain/usecases/update_product.dart';
import '../../domain/usecases/watch_products.dart';

final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>(
  (ref) => ProductRemoteDataSourceImpl(ref.watch(firestoreProvider)),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(ref.watch(productRemoteDataSourceProvider)),
);

final watchProductsProvider =
    Provider((ref) => WatchProducts(ref.watch(productRepositoryProvider)));
final addProductProvider =
    Provider((ref) => AddProduct(ref.watch(productRepositoryProvider)));
final updateProductProvider =
    Provider((ref) => UpdateProduct(ref.watch(productRepositoryProvider)));
final deleteProductProvider =
    Provider((ref) => DeleteProduct(ref.watch(productRepositoryProvider)));

final productsProvider = StreamProvider.autoDispose<List<ProductEntity>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return const Stream.empty();

  return ref.watch(watchProductsProvider)(uid).map(
        (either) => either.fold<List<ProductEntity>>(
          (failure) => throw failure,
          (products) => products,
        ),
      );
});