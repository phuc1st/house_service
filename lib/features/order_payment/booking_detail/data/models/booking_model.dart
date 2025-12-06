import 'package:equatable/equatable.dart';

class BookingModel extends Equatable {
  final String id;
  final String customerId;
  final String staffId;
  final String? houseProfileId;
  final String serviceName;
  final String selectedDate; // yyyy-MM-dd
  final String startTime; // HH:mm
  final int duration;
  final String address;
  final String? addressDetail;
  final String? notes;
  final double servicePricePerHour;
  final double serviceFeePercent;
  final int quantity;
  final double totalServicePrice;
  final double serviceFee;
  final double totalPrice;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BookingModel({
    required this.id,
    required this.customerId,
    required this.staffId,
    this.houseProfileId,
    required this.serviceName,
    required this.selectedDate,
    required this.startTime,
    required this.duration,
    required this.address,
    this.addressDetail,
    this.notes,
    required this.servicePricePerHour,
    required this.serviceFeePercent,
    required this.quantity,
    required this.totalServicePrice,
    required this.serviceFee,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      staffId: json['staffId'] as String,
      houseProfileId: json['houseProfileId'] as String?,
      serviceName: json['serviceName'] as String,
      selectedDate: json['selectedDate'] as String,
      startTime: json['startTime'] as String,
      duration: json['duration'] as int,
      address: json['address'] as String,
      addressDetail: json['addressDetail'] as String?,
      notes: json['notes'] as String?,
      servicePricePerHour: (json['servicePricePerHour'] as num).toDouble(),
      serviceFeePercent: (json['serviceFeePercent'] as num).toDouble(),
      quantity: json['quantity'] as int,
      totalServicePrice: (json['totalServicePrice'] as num).toDouble(),
      serviceFee: (json['serviceFee'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'staffId': staffId,
      'houseProfileId': houseProfileId,
      'serviceName': serviceName,
      'selectedDate': selectedDate,
      'startTime': startTime,
      'duration': duration,
      'address': address,
      'addressDetail': addressDetail,
      'notes': notes,
      'servicePricePerHour': servicePricePerHour,
      'serviceFeePercent': serviceFeePercent,
      'quantity': quantity,
      'totalServicePrice': totalServicePrice,
      'serviceFee': serviceFee,
      'totalPrice': totalPrice,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  BookingModel copyWith({
    String? id,
    String? customerId,
    String? staffId,
    String? houseProfileId,
    String? serviceName,
    String? selectedDate,
    String? startTime,
    int? duration,
    String? address,
    String? addressDetail,
    String? notes,
    double? servicePricePerHour,
    double? serviceFeePercent,
    int? quantity,
    double? totalServicePrice,
    double? serviceFee,
    double? totalPrice,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      staffId: staffId ?? this.staffId,
      houseProfileId: houseProfileId ?? this.houseProfileId,
      serviceName: serviceName ?? this.serviceName,
      selectedDate: selectedDate ?? this.selectedDate,
      startTime: startTime ?? this.startTime,
      duration: duration ?? this.duration,
      address: address ?? this.address,
      addressDetail: addressDetail ?? this.addressDetail,
      notes: notes ?? this.notes,
      servicePricePerHour: servicePricePerHour ?? this.servicePricePerHour,
      serviceFeePercent: serviceFeePercent ?? this.serviceFeePercent,
      quantity: quantity ?? this.quantity,
      totalServicePrice: totalServicePrice ?? this.totalServicePrice,
      serviceFee: serviceFee ?? this.serviceFee,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        staffId,
        houseProfileId,
        serviceName,
        selectedDate,
        startTime,
        duration,
        address,
        addressDetail,
        notes,
        servicePricePerHour,
        serviceFeePercent,
        quantity,
        totalServicePrice,
        serviceFee,
        totalPrice,
        status,
        createdAt,
        updatedAt,
      ];
}

// Request Model
class CreateBookingRequest extends Equatable {
  final String customerId;
  final String staffId;
  final String? houseProfileId;
  final String serviceName;
  final String selectedDate; // yyyy-MM-dd
  final String startTime; // HH:mm
  final int duration;
  final String address;
  final String? addressDetail;
  final String? notes;
  final double servicePricePerHour;
  final double serviceFeePercent;
  final int quantity;

  const CreateBookingRequest({
    required this.customerId,
    required this.staffId,
    this.houseProfileId,
    required this.serviceName,
    required this.selectedDate,
    required this.startTime,
    required this.duration,
    required this.address,
    this.addressDetail,
    this.notes,
    required this.servicePricePerHour,
    required this.serviceFeePercent,
    required this.quantity,
  });

  factory CreateBookingRequest.fromJson(Map<String, dynamic> json) {
    return CreateBookingRequest(
      customerId: json['customerId'] as String,
      staffId: json['staffId'] as String,
      houseProfileId: json['houseProfileId'] as String?,
      serviceName: json['serviceName'] as String,
      selectedDate: json['selectedDate'] as String,
      startTime: json['startTime'] as String,
      duration: json['duration'] as int,
      address: json['address'] as String,
      addressDetail: json['addressDetail'] as String?,
      notes: json['notes'] as String?,
      servicePricePerHour: (json['servicePricePerHour'] as num).toDouble(),
      serviceFeePercent: (json['serviceFeePercent'] as num).toDouble(),
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'staffId': staffId,
      'houseProfileId': houseProfileId,
      'serviceName': serviceName,
      'selectedDate': selectedDate,
      'startTime': startTime,
      'duration': duration,
      'address': address,
      'addressDetail': addressDetail,
      'notes': notes,
      'servicePricePerHour': servicePricePerHour,
      'serviceFeePercent': serviceFeePercent,
      'quantity': quantity,
    };
  }

  CreateBookingRequest copyWith({
    String? customerId,
    String? staffId,
    String? houseProfileId,
    String? serviceName,
    String? selectedDate,
    String? startTime,
    int? duration,
    String? address,
    String? addressDetail,
    String? notes,
    double? servicePricePerHour,
    double? serviceFeePercent,
    int? quantity,
  }) {
    return CreateBookingRequest(
      customerId: customerId ?? this.customerId,
      staffId: staffId ?? this.staffId,
      houseProfileId: houseProfileId ?? this.houseProfileId,
      serviceName: serviceName ?? this.serviceName,
      selectedDate: selectedDate ?? this.selectedDate,
      startTime: startTime ?? this.startTime,
      duration: duration ?? this.duration,
      address: address ?? this.address,
      addressDetail: addressDetail ?? this.addressDetail,
      notes: notes ?? this.notes,
      servicePricePerHour: servicePricePerHour ?? this.servicePricePerHour,
      serviceFeePercent: serviceFeePercent ?? this.serviceFeePercent,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [
        customerId,
        staffId,
        houseProfileId,
        serviceName,
        selectedDate,
        startTime,
        duration,
        address,
        addressDetail,
        notes,
        servicePricePerHour,
        serviceFeePercent,
        quantity,
      ];
}


