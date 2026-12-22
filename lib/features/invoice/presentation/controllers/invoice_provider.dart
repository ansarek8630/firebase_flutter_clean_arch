import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../data/datasources/invoice_remote_datasource.dart';
import '../../data/repositories/invoice_repo_impl.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';
import '../../domain/repository/invoice_repository.dart';

final invoiceRemoteDataSourceProvider = Provider<InvoiceRemoteDataSource>(
  (ref) => InvoiceRemoteDataSourceImpl(ref.watch(firestoreProvider)),
);

final invoiceRepositoryProvider = Provider<InvoiceRepository>(
  (ref) => InvoiceRepositoryImpl(ref.watch(invoiceRemoteDataSourceProvider)),
);

T _unwrap<T>(Either<Failure, T> either) =>
    either.fold<T>((failure) => throw failure, (value) => value);

final invoiceSummariesProvider =
    StreamProvider.autoDispose<List<InvoiceSummary>>((ref) {
  return ref
      .watch(invoiceRepositoryProvider)
      .watchInvoices()
      .map((either) => _unwrap(either));
});

final invoiceCustomersProvider =
    StreamProvider.autoDispose<List<CustomerLookup>>((ref) {
  return ref
      .watch(invoiceRepositoryProvider)
      .watchCustomers()
      .map((either) => _unwrap(either));
});

final invoiceItemsProvider =
    StreamProvider.autoDispose<List<ItemLookup>>((ref) {
  return ref
      .watch(invoiceRepositoryProvider)
      .watchItems()
      .map((either) => _unwrap(either));
});