import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/lookups.dart';
import '../repository/invoice_repository.dart';

class WatchInvoiceCustomers {
  const WatchInvoiceCustomers(this.repository);

  final InvoiceRepository repository;

  Stream<Either<Failure, List<CustomerLookup>>> call() =>
      repository.watchCustomers();
}
