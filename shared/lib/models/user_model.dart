import '../constants/app_constants.dart';
import 'date_parser.dart';

class AddressModel {
  final String id;
  final String label;
  final String fullName;
  final String phone;
  final String line1;
  final String line2;
  final String city;
  final String state;
  final String pincode;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.line1,
    this.line2 = '',
    required this.city,
    required this.state,
    required this.pincode,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  String get formatted =>
      '$line1${line2.isNotEmpty ? ', $line2' : ''}, $city, $state - $pincode';

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: (map['id'] ?? '').toString(),
      label: (map['label'] ?? 'Home').toString(),
      fullName: (map['fullName'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      line1: (map['line1'] ?? '').toString(),
      line2: (map['line2'] ?? '').toString(),
      city: (map['city'] ?? '').toString(),
      state: (map['state'] ?? '').toString(),
      pincode: (map['pincode'] ?? '').toString(),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      isDefault: map['isDefault'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'fullName': fullName,
        'phone': phone,
        'line1': line1,
        'line2': line2,
        'city': city,
        'state': state,
        'pincode': pincode,
        'latitude': latitude,
        'longitude': longitude,
        'isDefault': isDefault,
      };
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? approvalStatus;
  final String? businessName;
  final String? gstNumber;
  final String? fcmToken;
  final String? photoUrl;
  final bool isActive;
  final List<AddressModel> addresses;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.role = UserRoles.customer,
    this.approvalStatus,
    this.businessName,
    this.gstNumber,
    this.fcmToken,
    this.photoUrl,
    this.isActive = true,
    this.addresses = const [],
    this.latitude,
    this.longitude,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isDealer => role == UserRoles.dealer;
  bool get isAdmin => role == UserRoles.admin;
  bool get isCustomer => role == UserRoles.customer;
  bool get isApprovedDealer =>
      isDealer && approvalStatus == DealerApprovalStatus.approved;

  factory UserModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawAddresses = map['addresses'] as List<dynamic>? ?? const [];
    return UserModel(
      id: id ?? (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      role: (map['role'] ?? UserRoles.customer).toString(),
      approvalStatus: map['approvalStatus']?.toString(),
      businessName: map['businessName']?.toString(),
      gstNumber: map['gstNumber']?.toString(),
      fcmToken: map['fcmToken']?.toString(),
      photoUrl: map['photoUrl']?.toString(),
      isActive: map['isActive'] != false,
      addresses: rawAddresses
          .whereType<Map<String, dynamic>>()
          .map(AddressModel.fromMap)
          .toList(),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      createdAt: parseDateTime(map['createdAt']),
      updatedAt: parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'approvalStatus': approvalStatus,
        'businessName': businessName,
        'gstNumber': gstNumber,
        'fcmToken': fcmToken,
        'photoUrl': photoUrl,
        'isActive': isActive,
        'addresses': addresses.map((a) => a.toMap()).toList(),
        'latitude': latitude,
        'longitude': longitude,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  UserModel copyWith({
    String? name,
    String? phone,
    String? role,
    String? approvalStatus,
    String? businessName,
    String? gstNumber,
    String? fcmToken,
    String? photoUrl,
    bool? isActive,
    List<AddressModel>? addresses,
    double? latitude,
    double? longitude,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      businessName: businessName ?? this.businessName,
      gstNumber: gstNumber ?? this.gstNumber,
      fcmToken: fcmToken ?? this.fcmToken,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      addresses: addresses ?? this.addresses,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

