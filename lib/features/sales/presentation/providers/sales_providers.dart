import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../data/datasources/sales_remote_datasource.dart';
import '../../data/repositories/sales_repository_impl.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/repositories/sales_repository.dart';
import '../../domain/usecases/watch_sales.dart';

final salesRemoteDataSourceProvider = Provider<SalesRemoteDataSource>(
  (ref) => SalesRemoteDataSourceImpl(ref.watch(firestoreProvider)),
);

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => SalesRepositoryImpl(ref.watch(salesRemoteDataSourceProvider)),
);

final watchSalesProvider = Provider(
  (ref) => WatchSales(ref.watch(salesRepositoryProvider)),
);

final salesInvoicesProvider = StreamProvider<List<SalesInvoice>>((ref) {
  return ref
      .watch(watchSalesProvider)()
      .map(
        (result) => result.fold<List<SalesInvoice>>(
          (Failure failure) => throw failure,
          (invoices) => invoices,
        ),
      );
});
