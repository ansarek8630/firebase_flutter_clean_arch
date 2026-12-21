import '../../domain/entities/profile_entity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.id,
    required super.name,
    required super.email,
    super.photoBase64,
  });

  factory ProfileModel.fromMap(String id, Map<String, dynamic> map) =>
      ProfileModel(
        id: id,
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        photoBase64: map['photoBase64'] as String?,
      );
}