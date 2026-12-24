import 'dart:convert';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String mobileNumber;
  final String? photoBase64;

  const ProfileEntity({
    required this.id,
    required this.name,
    required this.email,
    this.mobileNumber = '',
    this.photoBase64,
  });

  Uint8List? get photoBytes {
    final data = photoBase64;
    if (data == null || data.isEmpty) return null;
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [id, name, email, mobileNumber, photoBase64];
}
