import 'package:equatable/equatable.dart';

class HouseProfileModel extends Equatable {
  final String id;
  final String userId;
  final String address;
  final String houseType;
  final String? area;
  final String? specialNotes;
  final List<RoomModel> rooms;
  final DateTime createdAt;
  final DateTime updatedAt;

  const HouseProfileModel({
    required this.id,
    required this.userId,
    required this.address,
    required this.houseType,
    this.area,
    this.specialNotes,
    required this.rooms,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HouseProfileModel.fromJson(Map<String, dynamic> json) {
    return HouseProfileModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      address: json['address'] as String,
      houseType: json['houseType'] as String,
      area: json['area'] as String?,
      specialNotes: json['specialNotes'] as String?,
      rooms: (json['rooms'] as List<dynamic>?)
              ?.map((room) => RoomModel.fromJson(room as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'address': address,
      'houseType': houseType,
      'area': area,
      'specialNotes': specialNotes,
      'rooms': rooms.map((room) => room.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  HouseProfileModel copyWith({
    String? id,
    String? userId,
    String? address,
    String? houseType,
    String? area,
    String? specialNotes,
    List<RoomModel>? rooms,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HouseProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      address: address ?? this.address,
      houseType: houseType ?? this.houseType,
      area: area ?? this.area,
      specialNotes: specialNotes ?? this.specialNotes,
      rooms: rooms ?? this.rooms,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        address,
        houseType,
        area,
        specialNotes,
        rooms,
        createdAt,
        updatedAt
      ];
}

class RoomModel extends Equatable {
  final String id;
  final String name;
  final String? priorityNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RoomModel({
    required this.id,
    required this.name,
    this.priorityNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'] as String,
      name: json['name'] as String,
      priorityNotes: json['priorityNotes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'priorityNotes': priorityNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  RoomModel copyWith({
    String? id,
    String? name,
    String? priorityNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RoomModel(
      id: id ?? this.id,
      name: name ?? this.name,
      priorityNotes: priorityNotes ?? this.priorityNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, name, priorityNotes, createdAt, updatedAt];
}

// Request Models
class HouseProfileRequestModel extends Equatable {
  final String userId;
  final String address;
  final String houseType;
  final String? area;
  final String? specialNotes;
  final List<RoomRequestModel> rooms;

  const HouseProfileRequestModel({
    required this.userId,
    required this.address,
    required this.houseType,
    this.area,
    this.specialNotes,
    required this.rooms,
  });

  factory HouseProfileRequestModel.fromJson(Map<String, dynamic> json) {
    return HouseProfileRequestModel(
      userId: json['userId'] as String,
      address: json['address'] as String,
      houseType: json['houseType'] as String,
      area: json['area'] as String?,
      specialNotes: json['specialNotes'] as String?,
      rooms: (json['rooms'] as List<dynamic>?)
              ?.map((room) =>
                  RoomRequestModel.fromJson(room as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'address': address,
      'houseType': houseType,
      'area': area,
      'specialNotes': specialNotes,
      'rooms': rooms.map((room) => room.toJson()).toList(),
    };
  }

  HouseProfileRequestModel copyWith({
    String? userId,
    String? address,
    String? houseType,
    String? area,
    String? specialNotes,
    List<RoomRequestModel>? rooms,
  }) {
    return HouseProfileRequestModel(
      userId: userId ?? this.userId,
      address: address ?? this.address,
      houseType: houseType ?? this.houseType,
      area: area ?? this.area,
      specialNotes: specialNotes ?? this.specialNotes,
      rooms: rooms ?? this.rooms,
    );
  }

  @override
  List<Object?> get props =>
      [userId, address, houseType, area, specialNotes, rooms];
}

class RoomRequestModel extends Equatable {
  final String name;
  final String? priorityNotes;

  const RoomRequestModel({
    required this.name,
    this.priorityNotes,
  });

  factory RoomRequestModel.fromJson(Map<String, dynamic> json) {
    return RoomRequestModel(
      name: json['name'] as String,
      priorityNotes: json['priorityNotes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'priorityNotes': priorityNotes,
    };
  }

  RoomRequestModel copyWith({
    String? name,
    String? priorityNotes,
  }) {
    return RoomRequestModel(
      name: name ?? this.name,
      priorityNotes: priorityNotes ?? this.priorityNotes,
    );
  }

  @override
  List<Object?> get props => [name, priorityNotes];
}




