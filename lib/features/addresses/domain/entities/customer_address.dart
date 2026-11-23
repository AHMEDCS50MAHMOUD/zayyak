import 'package:equatable/equatable.dart';

class CustomerAddress extends Equatable {
  const CustomerAddress({
    required this.id,
    required this.customerId,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.city,
    required this.street,
    required this.isDefault,
    required this.createdAt,
    this.area,
    this.building,
    this.floor,
    this.apartment,
    this.notes,
    this.lat,
    this.lng,
  });

  final String id;
  final String customerId;
  final String label;
  final String fullName;
  final String phone;
  final String city;
  final String? area;
  final String street;
  final String? building;
  final String? floor;
  final String? apartment;
  final String? notes;
  final double? lat;
  final double? lng;
  final bool isDefault;
  final DateTime createdAt;

  bool get hasGps => lat != null && lng != null;

  String get shortDisplay => '$city، $street';

  String get fullDisplay {
    final parts = [
      city,
      if (area != null) area,
      street,
      if (building != null) 'مبنى $building',
      if (floor != null) 'دور $floor',
      if (apartment != null) 'شقة $apartment',
    ];
    return parts.join(' - ');
  }

  @override
  List<Object?> get props => [
        id, customerId, label, fullName, phone,
        city, area, street, building, floor, apartment,
        notes, lat, lng, isDefault, createdAt,
      ];
}
