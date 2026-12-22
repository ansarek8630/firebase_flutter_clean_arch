import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../entities/lookups.dart';

abstract class InvoiceRepository {
  Stream<Either<Failure, List<InvoiceSummary>>> watchInvoices();
  Stream<Either<Failure, List<CustomerLookup>>> watchCustomers();
  Stream<Either<Failure, List<ItemLookup>>> watchItems();

  Future<Either<Failure, Invoice>> getInvoice(String type, String number);

  /// Preview of the next number. The real number is assigned when saving.
  Future<Either<Failure, String>> getNextInvoiceNumber(int year);

  /// [original] is the saved version when editing, null for a new invoice.
  Future<Either<Failure, Invoice>> saveInvoice(
    Invoice invoice, {
    Invoice? original,
  });

  Future<Either<Failure, Unit>> deleteInvoice(Invoice invoice);
}