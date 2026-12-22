import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class SignUp {
  final AuthRepository repository;
  SignUp(this.repository);

  Future<Either<Failure, UserEntity>> call(
    String name,
    String mobile,
    String email,
    String password,
  ) => repository.signUp(name, mobile, email, password);
}
