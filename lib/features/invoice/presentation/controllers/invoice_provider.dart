import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../data/datasources/invoice_remote_datasource.dart';
import '../../data/repositories/invoice_repo_impl.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';
import '../../domain/repository/invoice_repository.dart';
import '../../domain/usecases/delete_invoice.dart';
import '../../domain/usecases/get_invoice.dart';
import '../../domain/usecases/get_next_invoice_number.dart';
import '../../domain/usecases/save_invoice.dart';
import '../../domain/usecases/watch_invoice_customers.dart';
import '../../domain/usecases/watch_invoice_items.dart';
import '../../domain/usecases/watch_invoice_summaries.dart';

final invoiceRemoteDataSourceProvider = Provider<InvoiceRemoteDataSource>(
  (ref) => InvoiceRemoteDataSourceImpl(ref.watch(firestoreProvider)),
);

final invoiceRepositoryProvider = Provider<InvoiceRepository>(
  (ref) => InvoiceRepositoryImpl(ref.watch(invoiceRemoteDataSourceProvider)),
);

final watchInvoiceSummariesProvider = Provider(
  (ref) => WatchInvoiceSummaries(ref.watch(invoiceRepositoryProvider)),
);
final watchInvoiceCustomersProvider = Provider(
  (ref) => WatchInvoiceCustomers(ref.watch(invoiceRepositoryProvider)),
);
final watchInvoiceItemsProvider = Provider(
  (ref) => WatchInvoiceItems(ref.watch(invoiceRepositoryProvider)),
);
final getInvoiceProvider = Provider(
  (ref) => GetInvoice(ref.watch(invoiceRepositoryProvider)),
);
final getNextInvoiceNumberProvider = Provider(
  (ref) => GetNextInvoiceNumber(ref.watch(invoiceRepositoryProvider)),
);
final saveInvoiceProvider = Provider(
  (ref) => SaveInvoice(ref.watch(invoiceRepositoryProvider)),
);
final deleteInvoiceProvider = Provider(
  (ref) => DeleteInvoice(ref.watch(invoiceRepositoryProvider)),
);

T _unwrap<T>(Either<Failure, T> either) =>
    either.fold<T>((failure) => throw failure, (value) => value);

final invoiceSummariesProvider =
    StreamProvider.autoDispose<List<InvoiceSummary>>((ref) {
      return ref.watch(watchInvoiceSummariesProvider)().map(_unwrap);
    });

final invoiceCustomersProvider =
    StreamProvider.autoDispose<List<CustomerLookup>>((ref) {
      return ref.watch(watchInvoiceCustomersProvider)().map(_unwrap);
    });

final invoiceItemsProvider = StreamProvider.autoDispose<List<ItemLookup>>((
  ref,
) {
  return ref.watch(watchInvoiceItemsProvider)().map(_unwrap);
});
