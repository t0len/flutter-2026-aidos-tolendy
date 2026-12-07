import '../../../core/api/json_field.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.image,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: readField<num>(json, 'id').toInt(),
    username: readField<String>(json, 'username'),
    firstName: readField<String>(json, 'firstName'),
    lastName: readField<String>(json, 'lastName'),
    email: readField<String>(json, 'email'),
    image: readField<String?>(json, 'image'),
  );

  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String? image;

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'image': image,
  };
}
