import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../repository/invoice_repository.dart';

class GetInvoice {
  const GetInvoice(this.repository);

  final InvoiceRepository repository;

  Future<Either<Failure, Invoice>> call(String type, String number) =>
      repository.getInvoice(type, number);
}
