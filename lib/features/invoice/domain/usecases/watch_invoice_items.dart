import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/lookups.dart';
import '../repository/invoice_repository.dart';

class WatchInvoiceItems {
  const WatchInvoiceItems(this.repository);

  final InvoiceRepository repository;

  Stream<Either<Failure, List<ItemLookup>>> call() => repository.watchItems();
}
