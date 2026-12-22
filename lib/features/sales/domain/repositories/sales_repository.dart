import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/sales_invoice.dart';

abstract class SalesRepository {
  Stream<Either<Failure, List<SalesInvoice>>> watchSales();
}
