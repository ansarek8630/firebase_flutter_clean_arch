import '../entities/entities.dart';
import '../repositories/master_repository.dart';

class SaveMaster<T extends Master> {
  const SaveMaster(this.repository);

  final MasterRepository<T> repository;

  Future<void> call(T value, {required bool isNew}) =>
      repository.save(value, isNew: isNew);
}
