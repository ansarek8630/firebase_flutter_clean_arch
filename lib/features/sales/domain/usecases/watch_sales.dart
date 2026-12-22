import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/sales_invoice.dart';
import '../repositories/sales_repository.dart';

class WatchSales {
  const WatchSales(this.repository);

  final SalesRepository repository;

  Stream<Either<Failure, List<SalesInvoice>>> call() => repository.watchSales();
}
