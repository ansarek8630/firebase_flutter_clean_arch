import '../entities/entities.dart';
import '../repositories/master_repository.dart';

class DeleteMaster<T extends Master> {
  const DeleteMaster(this.repository);

  final MasterRepository<T> repository;

  Future<void> call(String code) => repository.delete(code);
}
