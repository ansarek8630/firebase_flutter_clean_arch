import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../repository/invoice_repository.dart';

class SaveInvoice {
  const SaveInvoice(this.repository);

  final InvoiceRepository repository;

  Future<Either<Failure, Invoice>> call(Invoice invoice, {Invoice? original}) =>
      repository.saveInvoice(invoice, original: original);
}
