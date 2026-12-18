import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repo_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) =>
    AuthRemoteDataSourceImpl(ref.watch(firebaseAuthProvider), ref.watch(firestoreProvider)));

final authRepositoryProvider = Provider<AuthRepository>(
    (ref) => AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider)));

final signInProvider = Provider((ref) => SignIn(ref.watch(authRepositoryProvider)));

final signUpProvider = Provider((ref) => SignUp(ref.watch(authRepositoryProvider)));

final signOutProvider = Provider((ref) => SignOut(ref.watch(authRepositoryProvider)));

final authStateProvider = StreamProvider<User?>(
    (ref) => ref.watch(firebaseAuthProvider).authStateChanges());