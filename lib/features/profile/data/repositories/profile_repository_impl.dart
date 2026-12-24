import 'dart:io';

import 'package:fpdart/fpdart.dart';

import 'package:firebase_flutter_clean_arch/core/error/exceptions.dart';
import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remote;
  ProfileRepositoryImpl(this.remote);

  @override
  Stream<Either<Failure, ProfileEntity>> watchProfile(String uid) async* {
    try {
      await for (final profile in remote.watchProfile(uid)) {
        yield Right(profile);
      }
    } on ServerException catch (e) {
      yield Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateProfile(
    String uid, {
    required String name,
    required String mobileNumber,
    File? image,
  }) async {
    try {
      await remote.updateProfile(
        uid,
        name: name,
        mobileNumber: mobileNumber,
        image: image,
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
