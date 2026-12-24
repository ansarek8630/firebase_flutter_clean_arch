import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/lookups.dart';
import '../../domain/repository/invoice_repository.dart';
import '../datasources/invoice_remote_datasource.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  final InvoiceRemoteDataSource remote;
  InvoiceRepositoryImpl(this.remote);

  Stream<Either<Failure, List<R>>> _watch<R>(Stream<List<R>> source) async* {
    try {
      await for (final value in source) {
        yield Right(value);
      }
    } on ServerException catch (e) {
      yield Left(ServerFailure(e.message));
    }
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Stream<Either<Failure, List<InvoiceSummary>>> watchInvoices() =>
      _watch<InvoiceSummary>(remote.watchInvoices());

  @override
  Stream<Either<Failure, List<CustomerLookup>>> watchCustomers() =>
      _watch<CustomerLookup>(remote.watchCustomers());

  @override
  Stream<Either<Failure, List<ItemLookup>>> watchItems() =>
      _watch<ItemLookup>(remote.watchItems());

  @override
  Future<Either<Failure, Invoice>> getInvoice(String type, String number) =>
      _guard<Invoice>(() => remote.getInvoice(type, number));

  @override
  Future<Either<Failure, String>> getNextInvoiceNumber(int year) =>
      _guard<String>(() => remote.peekNextNumber(year));

  @override
  Future<Either<Failure, Invoice>> saveInvoice(
    Invoice invoice, {
    Invoice? original,
  }) => _guard<Invoice>(() => remote.saveInvoice(invoice, original: original));

  @override
  Future<Either<Failure, Invoice>> recordPayment(
    Invoice invoice,
    double amount,
    String method,
  ) => _guard<Invoice>(() => remote.recordPayment(invoice, amount, method));

  @override
  Future<Either<Failure, Unit>> deleteInvoice(Invoice invoice) =>
      _guard<Unit>(() async {
        await remote.deleteInvoice(invoice);
        return unit;
      });
}
