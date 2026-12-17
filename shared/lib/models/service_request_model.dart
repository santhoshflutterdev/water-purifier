import '../constants/app_constants.dart';
import 'date_parser.dart';

class ServiceRequestModel {
  final String id;
  final String ticketNumber;
  final String userId;
  final String userName;
  final String userPhone;
  final String? productId;
  final String productName;
  final String serviceType;
  final DateTime preferredDate;
  final String preferredSlot;
  final String description;
  final String address;
  final double? latitude;
  final double? longitude;
  final String status;
  final String? assignedTechnician;
  final String? technicianPhone;
  final double estimatedCost;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ServiceRequestModel({
    required this.id,
    required this.ticketNumber,
    required this.userId,
    required this.userName,
    required this.userPhone,
    this.productId,
    required this.productName,
    required this.serviceType,
    required this.preferredDate,
    this.preferredSlot = '10:00 AM - 01:00 PM',
    required this.description,
    required this.address,
    this.latitude,
    this.longitude,
    this.status = ServiceStatus.requested,
    this.assignedTechnician,
    this.technicianPhone,
    this.estimatedCost = 0.0,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceRequestModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ServiceRequestModel(
      id: id ?? (map['id'] ?? '').toString(),
      ticketNumber: (map['ticketNumber'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      userName: (map['userName'] ?? '').toString(),
      userPhone: (map['userPhone'] ?? '').toString(),
      productId: map['productId']?.toString(),
      productName: (map['productName'] ?? '').toString(),
      serviceType: (map['serviceType'] ?? ServiceTypes.installation).toString(),
      preferredDate: parseDateTime(map['preferredDate']),
      preferredSlot:
          (map['preferredSlot'] ?? '10:00 AM - 01:00 PM').toString(),
      description: (map['description'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      status: (map['status'] ?? ServiceStatus.requested).toString(),
      assignedTechnician: map['assignedTechnician']?.toString(),
      technicianPhone: map['technicianPhone']?.toString(),
      estimatedCost: (map['estimatedCost'] as num?)?.toDouble() ?? 0.0,
      notes: (map['notes'] ?? '').toString(),
      createdAt: parseDateTime(map['createdAt']),
      updatedAt: parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'ticketNumber': ticketNumber,
        'userId': userId,
        'userName': userName,
        'userPhone': userPhone,
        'productId': productId,
        'productName': productName,
        'serviceType': serviceType,
        'preferredDate': preferredDate.toIso8601String(),
        'preferredSlot': preferredSlot,
        'description': description,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'status': status,
        'assignedTechnician': assignedTechnician,
        'technicianPhone': technicianPhone,
        'estimatedCost': estimatedCost,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

