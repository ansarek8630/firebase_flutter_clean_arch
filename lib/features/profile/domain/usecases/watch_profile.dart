import 'package:fpdart/fpdart.dart';

import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import '../entities/profile_entity.dart';
import '../repositories/profile_repository.dart';

class WatchProfile {
  final ProfileRepository repository;
  WatchProfile(this.repository);

  Stream<Either<Failure, ProfileEntity>> call(String uid) =>
      repository.watchProfile(uid);
}