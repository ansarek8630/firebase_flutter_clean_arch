import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../repository/invoice_repository.dart';

class GetNextInvoiceNumber {
  const GetNextInvoiceNumber(this.repository);

  final InvoiceRepository repository;

  Future<Either<Failure, String>> call(int year) =>
      repository.getNextInvoiceNumber(year);
}
