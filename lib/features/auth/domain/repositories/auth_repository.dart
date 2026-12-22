import 'package:firebase_flutter_clean_arch/core/error/failures.dart';
import 'package:firebase_flutter_clean_arch/features/auth/domain/entities/user_entity.dart';
import 'package:fpdart/fpdart.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signIn(String email, String password);
  Future<Either<Failure, UserEntity>> signUp(
    String name,
    String mobile,
    String email,
    String password,
  );
  Future<Either<Failure, Unit>> signOut();
}
