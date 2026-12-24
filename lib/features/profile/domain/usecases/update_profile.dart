import 'dart:io';

import 'package:fpdart/fpdart.dart';

import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import '../repositories/profile_repository.dart';

class UpdateProfile {
  final ProfileRepository repository;
  UpdateProfile(this.repository);

  Future<Either<Failure, Unit>> call(
    String uid, {
    required String name,
    required String mobileNumber,
    File? image,
  }) => repository.updateProfile(
    uid,
    name: name,
    mobileNumber: mobileNumber,
    image: image,
  );
}
