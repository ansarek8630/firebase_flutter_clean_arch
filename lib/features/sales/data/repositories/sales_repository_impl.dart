import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_remote_datasource.dart';

class SalesRepositoryImpl implements SalesRepository {
  const SalesRepositoryImpl(this.remote);

  final SalesRemoteDataSource remote;

  @override
  Stream<Either<Failure, List<SalesInvoice>>> watchSales() async* {
    try {
      await for (final invoices in remote.watchSales()) {
        yield Right(invoices);
      }
    } on ServerException catch (e) {
      yield Left(ServerFailure(e.message));
    }
  }
}
