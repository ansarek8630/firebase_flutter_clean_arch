import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(
    String name,
    String mobile,
    String email,
    String password,
  );
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  AuthRemoteDataSourceImpl(this.auth, this.firestore);

  @override
  Future<UserModel> signIn(String email, String password) async {
    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final doc = await firestore.collection('users').doc(cred.user!.uid).get();
      return UserModel.fromMap(cred.user!.uid, doc.data() ?? {'email': email});
    } on FirebaseAuthException catch (e) {
      throw ServerException(e.message ?? 'Sign in failed');
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load account');
    }
  }

  @override
  Future<UserModel> signUp(
    String name,
    String mobile,
    String email,
    String password,
  ) async {
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = UserModel(
        id: cred.user!.uid,
        name: name,
        mobile: mobile,
        email: email,
      );
      await firestore.collection('users').doc(user.id).set(user.toMap());
      return user;
    } on FirebaseAuthException catch (e) {
      throw ServerException(e.message ?? 'Sign up failed');
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not create account profile');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw ServerException(e.message ?? 'Sign out failed');
    }
  }
}
