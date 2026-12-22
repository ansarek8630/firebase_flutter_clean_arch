import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/invoice.dart';
import '../repository/invoice_repository.dart';

class WatchInvoiceSummaries {
  const WatchInvoiceSummaries(this.repository);

  final InvoiceRepository repository;

  Stream<Either<Failure, List<InvoiceSummary>>> call() =>
      repository.watchInvoices();
}
