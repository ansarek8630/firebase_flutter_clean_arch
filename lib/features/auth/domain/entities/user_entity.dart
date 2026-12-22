import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String mobile;
  final String email;
  const UserEntity({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
  });

  @override
  List<Object?> get props => [id, name, mobile, email];
}
