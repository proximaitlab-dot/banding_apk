import 'dart:convert';
import '../../../../core/utils/typedef.dart'; // Import DataMap
import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.instituteId,
    required super.role,
    super.token,
    super.instituteName,
    super.instituteProfileUrl,
  });

  // 1. Create from Map (JSON Object)
  factory UserModel.fromMap(DataMap map) {
    return UserModel(
      // Laravel ID is usually an Integer, but our Entity expects a String.
      // We use .toString() to be safe.
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      instituteId:
          int.tryParse(map['institute_id'].toString()) ??
          int.tryParse(map['institute_profile_id'].toString()) ??
          0, // Parse String to Int
      role: map['role'] ?? 'student', // Default to student if missing
      token: map['token'],
      instituteName: map['institute_name'],
      instituteProfileUrl: map['institute_profile_url'],
    );
  }

  // 2. To Map (If we need to save it to local storage later)
  DataMap toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'institute_id': instituteId, // Unified key
      'institute_profile_id':
          instituteId, // Keep for backward compatibility if needed
      'role': role,
      'token': token,
      'institute_name': instituteName,
      'institute_profile_url': instituteProfileUrl,
    };
  }

  // 3. From JSON String (Raw API response)
  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as DataMap);

  // 4. To JSON String
  String toJson() => json.encode(toMap());
  // 5. CopyWith
  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    int? instituteId,
    String? role,
    String? token,
    String? instituteName,
    String? instituteProfileUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      instituteId: instituteId ?? this.instituteId,
      role: role ?? this.role,
      token: token ?? this.token,
      instituteName: instituteName ?? this.instituteName,
      instituteProfileUrl: instituteProfileUrl ?? this.instituteProfileUrl,
    );
  }
}
