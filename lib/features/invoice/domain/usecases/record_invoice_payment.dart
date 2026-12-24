import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../repository/invoice_repository.dart';

class RecordInvoicePayment {
  const RecordInvoicePayment(this._repository);

  final InvoiceRepository _repository;

  Future<Either<Failure, Invoice>> call(
    Invoice invoice,
    double amount,
    String method,
  ) => _repository.recordPayment(invoice, amount, method);
}
