import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({required super.id, required super.name, required super.email});

  factory UserModel.fromMap(String id, Map<String, dynamic> map) => UserModel(
        id: id,
        name: map['name'] ?? '',
        email: map['email'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
