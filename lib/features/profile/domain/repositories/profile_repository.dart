import 'dart:io';
import 'package:fpdart/fpdart.dart';
import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import '../entities/profile_entity.dart';

abstract class ProfileRepository {
  Stream<Either<Failure, ProfileEntity>> watchProfile(String uid);

  Future<Either<Failure, Unit>> updateProfile(
    String uid, {
    required String name,
    required String mobileNumber,
    File? image,
  });
}
