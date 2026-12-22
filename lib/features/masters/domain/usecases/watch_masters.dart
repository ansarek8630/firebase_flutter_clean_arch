import '../entities/entities.dart';
import '../repositories/master_repository.dart';

class WatchMasters<T extends Master> {
  const WatchMasters(this.repository);

  final MasterRepository<T> repository;

  Stream<List<T>> call() => repository.watchAll();
}
