import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String name;
  final String email;
  final int instituteId;
  final String role;
  final String? token;
  final String? instituteName;
  final String? instituteProfileUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.instituteId,
    required this.role,
    this.token,
    this.instituteName,
    this.instituteProfileUrl,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    instituteId,
    role,
    token,
    instituteName,
    instituteProfileUrl,
  ];
}
