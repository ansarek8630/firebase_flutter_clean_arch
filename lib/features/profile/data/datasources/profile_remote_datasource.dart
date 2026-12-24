import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_flutter_clean_arch/core/error/exceptions.dart';
import '../models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Stream<ProfileModel> watchProfile(String uid);
  Future<void> updateProfile(
    String uid, {
    required String name,
    required String mobileNumber,
    File? image,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore firestore;
  ProfileRemoteDataSourceImpl(this.firestore);

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      firestore.collection('users').doc(uid);

  @override
  Stream<ProfileModel> watchProfile(String uid) async* {
    try {
      await for (final doc in _doc(uid).snapshots()) {
        yield ProfileModel.fromMap(doc.id, doc.data() ?? {});
      }
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load profile');
    }
  }

  @override
  Future<void> updateProfile(
    String uid, {
    required String name,
    required String mobileNumber,
    File? image,
  }) async {
    try {
      final data = <String, dynamic>{
        'name': name,
        'mobileNumber': mobileNumber,
      };
      if (image != null) {
        final bytes = await image.readAsBytes();
        if (bytes.length > 200 * 1024) {
          throw ServerException('Image is too large. Choose a smaller one.');
        }
        data['photoBase64'] = base64Encode(bytes);
      }
      await _doc(uid).set(data, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not update profile');
    }
  }
}
