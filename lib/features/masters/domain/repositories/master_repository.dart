import '../entities/entities.dart';

abstract class MasterRepository<T extends Master> {
  Stream<List<T>> watchAll();
  Future<T?> findByCode(String code);
  /// With [isNew], throws [DuplicateCode] instead of overwriting.
  Future<void> save(T value, {required bool isNew});
  Future<void> delete(String code);
}

class DuplicateCode implements Exception {
  const DuplicateCode(this.code);
  final String code;
  @override
  String toString() => 'Code $code already exists';
}
