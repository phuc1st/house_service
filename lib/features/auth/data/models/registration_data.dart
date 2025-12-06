import 'package:equatable/equatable.dart';

class RegistrationData extends Equatable {
  final String name;
  final String email;
  final String phone;
  final String? gender;
  final String role;

  const RegistrationData({
    required this.name,
    required this.email,
    required this.phone,
    this.gender,
    required this.role,
  });

  @override
  List<Object?> get props => [name, email, phone, gender, role];
}



