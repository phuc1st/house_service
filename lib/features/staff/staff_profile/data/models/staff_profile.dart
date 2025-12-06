import 'package:equatable/equatable.dart';

class StaffProfileModel extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String occupation;
  final String address;
  final String professionalDescription;
  final double averageRating;
  final int completedOrders;
  final String basicPricePerHour;
  final String startDate;
  final List<String> skills;
  final String avatarUrl;

  const StaffProfileModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.occupation,
    required this.address,
    required this.professionalDescription,
    required this.averageRating,
    required this.completedOrders,
    required this.basicPricePerHour,
    required this.startDate,
    required this.skills,
    required this.avatarUrl,
  });

  factory StaffProfileModel.fromJson(Map<String, dynamic> json) {
    return StaffProfileModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      occupation: json['occupation'] as String? ?? '',
      address: json['address'] as String? ?? '',
      professionalDescription: json['professionalDescription'] as String? ?? '',
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      completedOrders: json['completedOrders'] as int? ?? 0,
      basicPricePerHour: json['basicPricePerHour'] as String? ?? '0',
      startDate: json['startDate'] as String? ?? '',
      skills: (json['skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      avatarUrl: json['avatarUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'occupation': occupation,
      'address': address,
      'professionalDescription': professionalDescription,
      'averageRating': averageRating,
      'completedOrders': completedOrders,
      'basicPricePerHour': basicPricePerHour,
      'startDate': startDate,
      'skills': skills,
      'avatarUrl': avatarUrl,
    };
  }

  StaffProfileModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? email,
    String? phone,
    String? occupation,
    String? address,
    String? professionalDescription,
    double? averageRating,
    int? completedOrders,
    String? basicPricePerHour,
    String? startDate,
    List<String>? skills,
    String? avatarUrl,
  }) {
    return StaffProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      occupation: occupation ?? this.occupation,
      address: address ?? this.address,
      professionalDescription:
          professionalDescription ?? this.professionalDescription,
      averageRating: averageRating ?? this.averageRating,
      completedOrders: completedOrders ?? this.completedOrders,
      basicPricePerHour: basicPricePerHour ?? this.basicPricePerHour,
      startDate: startDate ?? this.startDate,
      skills: skills ?? this.skills,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        email,
        phone,
        occupation,
        address,
        professionalDescription,
        averageRating,
        completedOrders,
        basicPricePerHour,
        startDate,
        skills,
        avatarUrl,
      ];
}

// Update Request Model
class UpdateStaffProfileRequest extends Equatable {
  final String? occupation;
  final String? address;
  final String? professionalDescription;
  final String? basicPricePerHour;
  final String? startDate;
  final String? skills; // Comma-separated
  final String? avatarUrl;

  const UpdateStaffProfileRequest({
    this.occupation,
    this.address,
    this.professionalDescription,
    this.basicPricePerHour,
    this.startDate,
    this.skills,
    this.avatarUrl,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (occupation != null) map['occupation'] = occupation;
    if (address != null) map['address'] = address;
    if (professionalDescription != null) {
      map['professionalDescription'] = professionalDescription;
    }
    if (basicPricePerHour != null) map['basicPricePerHour'] = basicPricePerHour;
    if (startDate != null) map['startDate'] = startDate;
    if (skills != null) map['skills'] = skills;
    if (avatarUrl != null) map['avatarUrl'] = avatarUrl;
    return map;
  }

  @override
  List<Object?> get props => [
        occupation,
        address,
        professionalDescription,
        basicPricePerHour,
        startDate,
        skills,
        avatarUrl,
      ];
}






