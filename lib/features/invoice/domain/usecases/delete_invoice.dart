import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../repository/invoice_repository.dart';

class DeleteInvoice {
  const DeleteInvoice(this.repository);

  final InvoiceRepository repository;

  Future<Either<Failure, Unit>> call(Invoice invoice) =>
      repository.deleteInvoice(invoice);
}
